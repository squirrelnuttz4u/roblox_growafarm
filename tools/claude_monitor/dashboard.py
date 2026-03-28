"""
Claude Code CLI Agent Dashboard.

A rich terminal UI that displays:
- Live agent tree with status, tools, and progress
- Token usage counters (session / day / week / month)
- Usage charts and sparklines
- Real-time activity feed
"""

from rich.console import Console
from rich.panel import Panel
from rich.table import Table
from rich.tree import Tree
from rich.layout import Layout
from rich.text import Text
from rich.columns import Columns
from rich.bar import Bar
from rich.align import Align
from rich.rule import Rule
from rich import box

from . import agent_display
from . import token_tracker


console = Console()


# ── Formatting helpers ──────────────────────────────────────────────

def format_tokens(n):
    """Format token count with K/M suffix."""
    if n >= 1_000_000:
        return f"{n / 1_000_000:.1f}M"
    if n >= 1_000:
        return f"{n / 1_000:.1f}K"
    return str(n)


def make_bar(value, max_value, width=20, filled_char="█", empty_char="░", color="green"):
    """Create a text-based progress bar."""
    if max_value == 0:
        ratio = 0
    else:
        ratio = min(value / max_value, 1.0)
    filled = int(ratio * width)
    empty = width - filled
    bar_text = Text()
    bar_text.append(filled_char * filled, style=color)
    bar_text.append(empty_char * empty, style="dim white")
    bar_text.append(f" {value / max_value * 100:.0f}%" if max_value > 0 else " 0%", style="bold white")
    return bar_text


def sparkline(values, width=30):
    """Create a Unicode sparkline from a list of values."""
    if not values:
        return ""
    blocks = " ▁▂▃▄▅▆▇█"
    max_val = max(values) if max(values) > 0 else 1
    # Resample to fit width
    if len(values) > width:
        step = len(values) / width
        resampled = []
        for i in range(width):
            idx = int(i * step)
            resampled.append(values[idx])
        values = resampled
    result = ""
    for v in values:
        idx = int((v / max_val) * (len(blocks) - 1))
        result += blocks[idx]
    return result


# ── Agent Tree Rendering ────────────────────────────────────────────

def render_agent_node(tree_widget, agent_node, agent_tree):
    """Recursively render an agent node into a Rich Tree widget."""
    info = agent_node.type_info
    status_icon, status_color = agent_node.status_info

    # Build the agent label
    label = Text()
    label.append(f"{info['icon']} ", style=info["color"])
    label.append(f"{info['label']}", style=f"bold {info['color']}")
    label.append(f"  {status_icon} ", style=status_color)
    label.append(f"{agent_node.status.upper()}", style=f"bold {status_color}")
    label.append(f"  ⏱ {agent_node.elapsed}", style="dim white")

    # Token counts
    label.append(f"  ↓", style="bold green")
    label.append(f"{format_tokens(agent_node.tokens_in)}", style="green")
    label.append(f" ↑", style="bold yellow")
    label.append(f"{format_tokens(agent_node.tokens_out)}", style="yellow")

    branch = tree_widget.add(label)

    # Task description
    if agent_node.task_description:
        task_line = Text()
        task_line.append("  📋 ", style="dim")
        task_line.append(agent_node.task_description, style="italic dim white")
        branch.add(task_line)

    # Current tool activity
    if agent_node.current_tool:
        tool_line = Text()
        tool_line.append(f"  {agent_node.tool_icon} ", style="dim")
        tool_line.append(f"{agent_node.current_tool}", style="bold cyan")
        if agent_node.tool_description:
            tool_line.append(f" → {agent_node.tool_description}", style="dim cyan")
        branch.add(tool_line)

    # Progress bar
    if agent_node.progress_pct > 0:
        progress_line = Text("  ")
        bar_color = "green" if agent_node.progress_pct > 70 else "yellow" if agent_node.progress_pct > 30 else "red"
        progress_line.append_text(make_bar(agent_node.progress_pct, 100, width=15, color=bar_color))
        branch.add(progress_line)

    # Render children
    for child_id in agent_node.children:
        if child_id in agent_tree.agents:
            render_agent_node(branch, agent_tree.agents[child_id], agent_tree)

    return branch


def render_agent_tree(agent_tree):
    """Render the full agent tree as a Rich Panel."""
    total_in, total_out = agent_tree.get_total_tokens()
    active_count = agent_tree.get_active_count()

    header = Text()
    header.append("🤖 CLAUDE CODE AGENTS", style="bold white")
    header.append(f"  │  ", style="dim")
    header.append(f"{active_count}", style="bold green")
    header.append(f" active", style="dim green")
    header.append(f"  │  ", style="dim")
    header.append(f"Total: ↓{format_tokens(total_in)} ↑{format_tokens(total_out)}", style="dim white")

    tree_widget = Tree(header)

    if agent_tree.root_id and agent_tree.root_id in agent_tree.agents:
        root = agent_tree.agents[agent_tree.root_id]
        render_agent_node(tree_widget, root, agent_tree)

    return Panel(
        tree_widget,
        title="[bold cyan]┌─ Agent Hierarchy ─┐[/]",
        border_style="cyan",
        box=box.DOUBLE,
        padding=(1, 2),
    )


# ── Token Usage Panels ──────────────────────────────────────────────

def render_token_summary():
    """Render the token usage summary across all time periods."""
    stats = token_tracker.get_all_stats()

    table = Table(
        box=box.SIMPLE_HEAVY,
        show_header=True,
        header_style="bold magenta",
        padding=(0, 2),
        expand=True,
    )
    table.add_column("Period", style="bold white", justify="center", width=10)
    table.add_column("Tokens In ↓", style="green", justify="right", width=14)
    table.add_column("Tokens Out ↑", style="yellow", justify="right", width=14)
    table.add_column("Cache Read", style="cyan", justify="right", width=14)
    table.add_column("Cache Write", style="blue", justify="right", width=14)
    table.add_column("Total", style="bold white", justify="right", width=14)
    table.add_column("Sessions", justify="center", width=10)

    periods = [
        ("Session", stats["session"], None),
        ("Today", stats["day"], stats["day"].get("session_count")),
        ("Week", stats["week"], stats["week"].get("session_count")),
        ("Month", stats["month"], stats["month"].get("session_count")),
    ]

    for label, s, sess_count in periods:
        total = s["tokens_in"] + s["tokens_out"]
        table.add_row(
            f"[bold]{label}[/]",
            format_tokens(s["tokens_in"]),
            format_tokens(s["tokens_out"]),
            format_tokens(s.get("cache_read", 0)),
            format_tokens(s.get("cache_write", 0)),
            f"[bold]{format_tokens(total)}[/]",
            str(sess_count) if sess_count else "—",
        )

    return Panel(
        table,
        title="[bold magenta]┌─ Token Usage Counter ─┐[/]",
        border_style="magenta",
        box=box.DOUBLE,
        padding=(1, 1),
    )


def render_hourly_chart():
    """Render an hourly usage chart for today."""
    hourly = token_tracker.get_hourly_breakdown()

    in_values = [hourly[h]["tokens_in"] for h in range(24)]
    out_values = [hourly[h]["tokens_out"] for h in range(24)]

    chart = Text()
    chart.append("  Tokens In  (today):  ", style="green")
    chart.append(sparkline(in_values, width=24), style="green")
    chart.append("\n")
    chart.append("  Tokens Out (today):  ", style="yellow")
    chart.append(sparkline(out_values, width=24), style="yellow")
    chart.append("\n")
    chart.append("                       ", style="dim")
    chart.append("0h      6h      12h     18h  23h", style="dim white")

    return Panel(
        chart,
        title="[bold green]┌─ Hourly Activity ─┐[/]",
        border_style="green",
        box=box.ROUNDED,
        padding=(0, 1),
    )


def render_daily_chart():
    """Render a daily usage chart for the past 7 days."""
    daily = token_tracker.get_daily_breakdown(days=7)

    table = Table(box=box.SIMPLE, show_header=True, header_style="bold", expand=True, padding=(0, 1))
    table.add_column("Day", style="bold white", width=12)
    table.add_column("In ↓", style="green", justify="right", width=10)
    table.add_column("Out ↑", style="yellow", justify="right", width=10)
    table.add_column("", width=30)

    max_total = max((v["tokens_in"] + v["tokens_out"]) for v in daily.values()) if daily else 1

    for day, vals in daily.items():
        total = vals["tokens_in"] + vals["tokens_out"]
        bar = make_bar(total, max_total, width=25, color="cyan")
        table.add_row(day, format_tokens(vals["tokens_in"]), format_tokens(vals["tokens_out"]), bar)

    return Panel(
        table,
        title="[bold yellow]┌─ 7-Day Trend ─┐[/]",
        border_style="yellow",
        box=box.ROUNDED,
        padding=(0, 1),
    )


def render_cost_estimate():
    """Render estimated API cost based on token usage."""
    stats = token_tracker.get_all_stats()

    # Approximate pricing (Claude Opus-class)
    INPUT_COST_PER_1M = 15.0    # $/1M tokens
    OUTPUT_COST_PER_1M = 75.0   # $/1M tokens
    CACHE_READ_PER_1M = 1.50    # $/1M tokens
    CACHE_WRITE_PER_1M = 3.75   # $/1M tokens

    def calc_cost(s):
        cost = (s["tokens_in"] / 1_000_000) * INPUT_COST_PER_1M
        cost += (s["tokens_out"] / 1_000_000) * OUTPUT_COST_PER_1M
        cost += (s.get("cache_read", 0) / 1_000_000) * CACHE_READ_PER_1M
        cost += (s.get("cache_write", 0) / 1_000_000) * CACHE_WRITE_PER_1M
        return cost

    table = Table(box=box.SIMPLE, show_header=False, expand=True, padding=(0, 2))
    table.add_column("Period", style="bold white", width=10)
    table.add_column("Est. Cost", style="bold green", justify="right", width=12)

    for label, key in [("Session", "session"), ("Today", "day"), ("Week", "week"), ("Month", "month")]:
        cost = calc_cost(stats[key])
        table.add_row(label, f"${cost:.2f}")

    return Panel(
        table,
        title="[bold red]┌─ Cost Estimate ─┐[/]",
        subtitle="[dim]Based on Opus pricing[/]",
        border_style="red",
        box=box.ROUNDED,
        padding=(0, 1),
    )


# ── Main Dashboard Layout ──────────────────────────────────────────

def render_header():
    """Render the dashboard header."""
    header = Text()
    header.append("╔══════════════════════════════════════════════════════════════════════════════╗\n", style="bold cyan")
    header.append("║", style="bold cyan")
    header.append("          🖥️  CLAUDE CODE CLI MONITOR  —  Agent & Token Dashboard           ", style="bold white")
    header.append("║\n", style="bold cyan")
    header.append("╚══════════════════════════════════════════════════════════════════════════════╝", style="bold cyan")
    return header


def render_dashboard(agent_tree=None, demo=False):
    """Render the complete dashboard to the terminal."""
    if demo:
        if agent_tree is None:
            agent_tree = agent_display.generate_demo_tree()
        sessions_generated, _ = token_tracker.generate_demo_data()

    console.clear()

    # Header
    console.print(render_header())
    console.print()

    # Agent tree panel
    if agent_tree:
        console.print(render_agent_tree(agent_tree))
        console.print()

    # Token usage table
    console.print(render_token_summary())
    console.print()

    # Charts row - hourly and cost side by side
    hourly_panel = render_hourly_chart()
    cost_panel = render_cost_estimate()
    console.print(Columns([hourly_panel, cost_panel], expand=True, equal=True))
    console.print()

    # Daily trend
    console.print(render_daily_chart())
    console.print()

    # Footer
    footer = Text()
    footer.append("  ⌨  ", style="dim")
    footer.append("q", style="bold yellow")
    footer.append(" quit  │  ", style="dim")
    footer.append("r", style="bold yellow")
    footer.append(" refresh  │  ", style="dim")
    footer.append("d", style="bold yellow")
    footer.append(" demo data  │  ", style="dim")
    footer.append("s", style="bold yellow")
    footer.append(" session stats  │  ", style="dim")
    footer.append("c", style="bold yellow")
    footer.append(" clear data", style="dim")
    console.print(Panel(footer, border_style="dim", box=box.ROUNDED))


def render_compact_status(agent_tree=None):
    """Render a compact one-line status suitable for embedding in prompts."""
    stats = token_tracker.get_session_stats()
    total = stats["tokens_in"] + stats["tokens_out"]

    line = Text()
    line.append("Claude ", style="bold cyan")

    if agent_tree:
        active = agent_tree.get_active_count()
        line.append(f"[{active} agents] ", style="bold green")

    line.append(f"↓{format_tokens(stats['tokens_in'])} ", style="green")
    line.append(f"↑{format_tokens(stats['tokens_out'])} ", style="yellow")
    line.append(f"Σ{format_tokens(total)}", style="bold white")

    return line
