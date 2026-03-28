"""
Claude Code CLI Monitor - Entry Point.

Usage:
    python -m claude_monitor              # Launch dashboard with demo data
    python -m claude_monitor --demo       # Generate demo data and display
    python -m claude_monitor --compact    # Show compact one-line status
    python -m claude_monitor --live       # Live auto-refresh mode (every 5s)
    python -m claude_monitor --stats      # Show stats only (no agent tree)
    python -m claude_monitor --reset      # Clear all stored token data
"""

import argparse
import sys
import time

from rich.console import Console
from rich.live import Live
from rich.text import Text

from . import dashboard
from . import token_tracker
from . import agent_display


console = Console()


def main():
    parser = argparse.ArgumentParser(
        description="Claude Code CLI Monitor - Agent & Token Dashboard",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python -m claude_monitor              Show dashboard with demo data
  python -m claude_monitor --live       Auto-refreshing live dashboard
  python -m claude_monitor --compact    One-line status for shell prompts
  python -m claude_monitor --stats      Token stats only (no agent tree)
  python -m claude_monitor --reset      Clear all historical data
        """,
    )
    parser.add_argument("--demo", action="store_true", help="Generate and display demo data")
    parser.add_argument("--compact", action="store_true", help="Show compact one-line status")
    parser.add_argument("--live", action="store_true", help="Live auto-refresh mode")
    parser.add_argument("--stats", action="store_true", help="Show token stats only")
    parser.add_argument("--reset", action="store_true", help="Clear all stored data")
    parser.add_argument("--interval", type=int, default=5, help="Refresh interval in seconds (for --live)")

    args = parser.parse_args()

    if args.reset:
        token_tracker._ensure_data_dir()
        token_tracker._save_data({"sessions": [], "current_session": None})
        console.print("[bold green]✓[/] Token data cleared.")
        return

    if args.compact:
        tree = agent_display.generate_demo_tree()
        console.print(dashboard.render_compact_status(tree))
        return

    if args.stats:
        # Generate demo data if none exists
        try:
            stats = token_tracker.get_all_stats()
            if all(v == 0 for v in stats["session"].values()):
                token_tracker.generate_demo_data()
        except Exception:
            token_tracker.generate_demo_data()

        console.print(dashboard.render_header())
        console.print()
        console.print(dashboard.render_token_summary())
        console.print()
        console.print(dashboard.render_hourly_chart())
        console.print()
        console.print(dashboard.render_daily_chart())
        console.print()
        console.print(dashboard.render_cost_estimate())
        return

    if args.live:
        console.print("[bold cyan]Starting live dashboard... Press Ctrl+C to exit[/]")
        try:
            while True:
                tree = agent_display.generate_demo_tree()
                dashboard.render_dashboard(agent_tree=tree, demo=True)
                time.sleep(args.interval)
        except KeyboardInterrupt:
            console.print("\n[bold yellow]Dashboard stopped.[/]")
        return

    # Default: show dashboard with demo data
    dashboard.render_dashboard(demo=True)


if __name__ == "__main__":
    main()
