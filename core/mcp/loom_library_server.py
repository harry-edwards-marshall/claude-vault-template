#!/usr/bin/env python3
"""
Loom Library MCP Server

Provides authenticated access to your Loom video library via Loom's
internal GraphQL API. Requires a browser session cookie stored at
~/.loom_cookie (see core/mcp/loom_cookie_refresh.md for setup).

Tools:
- loom_check_auth: Test if the stored cookie is still valid
- loom_list_my_videos_today: List all videos you recorded today
- loom_get_transcript: Fetch transcript for a video by ID or URL
"""

import os
import re
import ssl
import json
import logging
from pathlib import Path
from datetime import datetime, timezone
from typing import Optional
from urllib.request import Request, urlopen
from urllib.error import URLError, HTTPError

try:
    import certifi
    _SSL_CTX = ssl.create_default_context(cafile=certifi.where())
except ImportError:
    _SSL_CTX = None

from mcp.server import Server, NotificationOptions
from mcp.server.models import InitializationOptions
import mcp.server.stdio
import mcp.types as types

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

GRAPHQL_URL = "https://www.loom.com/graphql"
COOKIE_PATH = Path.home() / ".loom_cookie"
TIMEOUT_S = 30


def _read_cookie() -> Optional[str]:
    """Read the Loom session cookie from disk. Returns None if missing."""
    if not COOKIE_PATH.exists():
        return None
    cookie = COOKIE_PATH.read_text().strip()
    return cookie if cookie else None


def _graphql(operation_name: str, variables: dict, query: str, cookie: str) -> dict:
    """Execute a GraphQL request against Loom's API."""
    payload = json.dumps({
        "operationName": operation_name,
        "variables": variables,
        "query": query,
    }).encode("utf-8")

    req = Request(
        GRAPHQL_URL,
        data=payload,
        headers={
            "Content-Type": "application/json",
            "Cookie": cookie,
        },
        method="POST",
    )
    with urlopen(req, timeout=TIMEOUT_S, context=_SSL_CTX) as resp:
        return json.loads(resp.read().decode("utf-8"))


def _extract_video_id(url_or_id: str) -> str:
    """Extract a Loom video ID from a URL or return the raw ID."""
    match = re.search(r"loom\.com/share/([a-f0-9]+)", url_or_id)
    if match:
        return match.group(1)
    if re.fullmatch(r"[a-f0-9]+", url_or_id):
        return url_or_id
    return url_or_id


GET_LOOMS_QUERY = """
query GetLoomsForLibrary($limit: Int!, $cursor: String, $source: LoomsSource!,
    $sortType: LoomsSortType!, $sortOrder: LoomsSortOrder!,
    $filters: [[LoomsCollectionFilter!]!]) {
  getLooms {
    __typename
    ... on GetLoomsPayload {
      videos(first: $limit, after: $cursor, source: $source,
             sortType: $sortType, sortOrder: $sortOrder, filters: $filters) {
        edges {
          node {
            id name createdAt playable_duration
            folder { id name }
          }
        }
        pageInfo { endCursor hasNextPage }
      }
    }
  }
}
"""

GET_TRANSCRIPT_QUERY = """
query FetchVideoTranscript($videoId: ID!) {
  fetchVideoTranscript(videoId: $videoId) {
    ... on VideoTranscriptDetails {
      source_url
    }
  }
}
"""


def _fetch_library(cookie: str, max_pages: int = 5) -> list[dict]:
    """Fetch the user's video library with pagination."""
    all_videos = []
    cursor = None

    for _ in range(max_pages):
        variables = {
            "source": "MINE",
            "sortType": "RECENT",
            "sortOrder": "DESC",
            "filters": [[{"type": "CREATED_BY_ME"}]],
            "limit": 50,
            "cursor": cursor,
        }
        data = _graphql("GetLoomsForLibrary", variables, GET_LOOMS_QUERY, cookie)
        edges = (
            data.get("data", {})
            .get("getLooms", {})
            .get("videos", {})
            .get("edges", [])
        )
        page_info = (
            data.get("data", {})
            .get("getLooms", {})
            .get("videos", {})
            .get("pageInfo", {})
        )

        for edge in edges:
            node = edge.get("node", {})
            all_videos.append(node)

        if page_info.get("hasNextPage"):
            cursor = page_info.get("endCursor")
        else:
            break

    return all_videos


def _filter_today(videos: list[dict]) -> list[dict]:
    """Filter videos to only those created today (local time)."""
    today_str = datetime.now().strftime("%Y-%m-%d")
    return [v for v in videos if v.get("createdAt", "").startswith(today_str)]


def _format_duration(seconds) -> str:
    """Format seconds into a human-readable duration."""
    if not seconds:
        return "unknown"
    try:
        s = int(float(seconds))
    except (ValueError, TypeError):
        return "unknown"
    if s < 60:
        return f"{s}s"
    m, s = divmod(s, 60)
    if m < 60:
        return f"{m}m {s}s" if s else f"{m}m"
    h, m = divmod(m, 60)
    return f"{h}h {m}m"


def _fetch_transcript(video_id: str, cookie: str) -> Optional[str]:
    """Fetch a video transcript via the fetchVideoTranscript query.

    Returns None on any network or parsing failure — callers surface a
    clean error to the user rather than crashing the whole tool call.
    """
    try:
        data = _graphql(
            "FetchVideoTranscript",
            {"videoId": video_id},
            GET_TRANSCRIPT_QUERY,
            cookie,
        )
        transcript_data = data.get("data", {}).get("fetchVideoTranscript", {})
        source_url = transcript_data.get("source_url")

        if not source_url:
            return None

        req = Request(source_url)
        with urlopen(req, timeout=TIMEOUT_S, context=_SSL_CTX) as resp:
            content = resp.read().decode("utf-8")

        return _parse_json_transcript(content)
    except (URLError, HTTPError, json.JSONDecodeError, UnicodeDecodeError, ssl.SSLError) as e:
        logger.warning("Transcript fetch failed for %s: %s", video_id, e)
        return None


def _parse_json_transcript(content: str) -> str:
    """Parse a Loom JSON transcript into plain text."""
    data = json.loads(content)
    if isinstance(data, dict) and "phrases" in data:
        parts = [p.get("value", "").strip() for p in data["phrases"] if p.get("value")]
        return " ".join(parts)
    if isinstance(data, list):
        parts = []
        for item in data:
            text = item.get("text", "") or item.get("value", "")
            if text:
                parts.append(text.strip())
        return " ".join(parts)
    if isinstance(data, dict):
        sentences = data.get("sentences", data.get("words", []))
        if isinstance(sentences, list):
            parts = [s.get("text", "") for s in sentences if s.get("text")]
            return " ".join(parts)
    return str(data)


def _parse_vtt(content: str) -> str:
    """Parse a WebVTT file into plain text, removing timestamps and headers."""
    lines = content.strip().split("\n")
    text_lines = []
    seen = set()
    for line in lines:
        line = line.strip()
        if not line:
            continue
        if line.startswith("WEBVTT") or line.startswith("NOTE"):
            continue
        if "-->" in line:
            continue
        if re.fullmatch(r"\d+", line):
            continue
        clean = re.sub(r"<[^>]+>", "", line).strip()
        if clean and clean not in seen:
            seen.add(clean)
            text_lines.append(clean)
    return " ".join(text_lines)


# --- MCP Server ---

app = Server("loom-library-mcp")


@app.list_tools()
async def handle_list_tools() -> list[types.Tool]:
    return [
        types.Tool(
            name="loom_list_my_videos_today",
            description="List all Loom videos you recorded today",
            inputSchema={
                "type": "object",
                "properties": {
                    "include_all_recent": {
                        "type": "boolean",
                        "description": (
                            "If true, return the most recent 50 videos instead "
                            "of only today's. Useful for debugging."
                        ),
                    }
                },
            },
        ),
        types.Tool(
            name="loom_get_transcript",
            description="Fetch the transcript for a Loom video by URL or video ID",
            inputSchema={
                "type": "object",
                "properties": {
                    "video": {
                        "type": "string",
                        "description": (
                            "Loom video URL (e.g. https://www.loom.com/share/abc123) "
                            "or video ID"
                        ),
                    }
                },
                "required": ["video"],
            },
        ),
    ]


@app.call_tool()
async def handle_call_tool(
    name: str, arguments: dict | None
) -> list[types.TextContent]:
    arguments = arguments or {}

    if name == "loom_list_my_videos_today":
        cookie = _read_cookie()
        if not cookie:
            return [types.TextContent(type="text", text=json.dumps({
                "success": False,
                "error": f"No cookie file at {COOKIE_PATH}",
            }, indent=2))]

        try:
            all_videos = _fetch_library(cookie, max_pages=2)
        except (URLError, HTTPError) as e:
            return [types.TextContent(type="text", text=json.dumps({
                "success": False,
                "error": f"Failed to fetch library: {e}",
            }, indent=2))]

        include_all = arguments.get("include_all_recent", False)
        videos = all_videos if include_all else _filter_today(all_videos)

        formatted = []
        for v in videos:
            formatted.append({
                "id": v.get("id"),
                "name": v.get("name"),
                "url": f"https://www.loom.com/share/{v.get('id')}",
                "created_at": v.get("createdAt"),
                "duration": _format_duration(v.get("playable_duration")),
                "folder": v.get("folder", {}).get("name") if v.get("folder") else None,
            })

        return [types.TextContent(type="text", text=json.dumps({
            "success": True,
            "date": datetime.now().strftime("%Y-%m-%d"),
            "count": len(formatted),
            "videos": formatted,
        }, indent=2))]

    elif name == "loom_get_transcript":
        video_input = arguments.get("video", "")
        video_id = _extract_video_id(video_input)

        if not video_id:
            return [types.TextContent(type="text", text=json.dumps({
                "success": False,
                "error": "Could not extract video ID from input",
            }, indent=2))]

        cookie = _read_cookie()
        if not cookie:
            return [types.TextContent(type="text", text=json.dumps({
                "success": False,
                "error": f"No cookie file at {COOKIE_PATH}",
            }, indent=2))]

        try:
            transcript = _fetch_transcript(video_id, cookie)
        except (URLError, HTTPError) as e:
            return [types.TextContent(type="text", text=json.dumps({
                "success": False,
                "error": f"Failed to fetch transcript: {e}",
            }, indent=2))]

        if transcript:
            return [types.TextContent(type="text", text=json.dumps({
                "success": True,
                "video_id": video_id,
                "url": f"https://www.loom.com/share/{video_id}",
                "transcript": transcript,
            }, indent=2))]
        else:
            return [types.TextContent(type="text", text=json.dumps({
                "success": False,
                "video_id": video_id,
                "error": "No transcript available for this video",
            }, indent=2))]

    else:
        return [types.TextContent(type="text", text=json.dumps({
            "error": f"Unknown tool: {name}",
        }, indent=2))]


async def _main():
    logger.info("Starting Loom Library MCP Server")
    cookie = _read_cookie()
    if cookie:
        logger.info("Loom cookie found at %s", COOKIE_PATH)
    else:
        logger.warning("No Loom cookie at %s — auth tools will fail", COOKIE_PATH)

    async with mcp.server.stdio.stdio_server() as (read_stream, write_stream):
        await app.run(
            read_stream,
            write_stream,
            InitializationOptions(
                server_name="loom-library-mcp",
                server_version="1.0.0",
                capabilities=app.get_capabilities(
                    notification_options=NotificationOptions(),
                    experimental_capabilities={},
                ),
            ),
        )


def main():
    import asyncio
    asyncio.run(_main())


if __name__ == "__main__":
    main()
