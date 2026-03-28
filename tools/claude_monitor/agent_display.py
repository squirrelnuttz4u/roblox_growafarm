"""
Agent Display Module for Claude Code CLI Monitor.

Provides rich terminal rendering of active Claude Code agents,
showing their hierarchy, status, and resource usage in real-time.
"""

import random
import time
from datetime import datetime, timedelta


# ── Agent state models ──────────────────────────────────────────────

AGENT_TYPES = {
    "main": {"icon": "◉", "color": "bold cyan", "label": "Main Agent"},
    "general-purpose": {"icon": "◆", "color": "bold green", "label": "General Purpose"},
    "Explore": {"icon": "◈", "color": "bold yellow", "label": "Explorer"},
    "Plan": {"icon": "◇", "color": "bold magenta", "label": "Planner"},
    "test-runner": {"icon": "▶", "color": "bold red", "label": "Test Runner"},
    "claude-code-guide": {"icon": "◎", "color": "bold blue", "label": "Guide"},
    "statusline-setup": {"icon": "▣", "color": "bold white", "label": "Status Line"},
}

STATUS_ICONS = {
    "running": ("●", "green"),
    "thinking": ("◐", "yellow"),
    "tool_call": ("⚡", "cyan"),
    "waiting": ("○", "dim white"),
    "completed": ("✓", "green"),
    "error": ("✗", "red"),
}

TOOL_ICONS = {
    "Read": "📄",
    "Write": "📝",
    "Edit": "✏️",
    "Bash": "💻",
    "Grep": "🔍",
    "Glob": "📂",
    "Agent": "🤖",
    "WebSearch": "🌐",
    "WebFetch": "🌍",
}


class AgentNode:
    """Represents a single agent in the agent tree."""

    def __init__(self, agent_id, agent_type="main", parent_id=None):
        self.agent_id = agent_id
        self.agent_type = agent_type
        self.parent_id = parent_id
        self.status = "running"
        self.current_tool = None
        self.tool_description = ""
        self.tokens_in = 0
        self.tokens_out = 0
        self.start_time = datetime.now()
        self.last_activity = datetime.now()
        self.children = []
        self.task_description = ""
        self.progress_pct = 0

    @property
    def elapsed(self):
        delta = datetime.now() - self.start_time
        total_seconds = int(delta.total_seconds())
        mins, secs = divmod(total_seconds, 60)
        return f"{mins}m {secs}s"

    @property
    def type_info(self):
        return AGENT_TYPES.get(self.agent_type, AGENT_TYPES["main"])

    @property
    def status_info(self):
        return STATUS_ICONS.get(self.status, STATUS_ICONS["running"])

    @property
    def tool_icon(self):
        if self.current_tool:
            return TOOL_ICONS.get(self.current_tool, "🔧")
        return ""


class AgentTree:
    """Manages the tree of active agents."""

    def __init__(self):
        self.agents = {}
        self.root_id = None

    def add_agent(self, agent_id, agent_type="main", parent_id=None, task=""):
        node = AgentNode(agent_id, agent_type, parent_id)
        node.task_description = task
        self.agents[agent_id] = node

        if parent_id and parent_id in self.agents:
            self.agents[parent_id].children.append(agent_id)
        elif not parent_id:
            self.root_id = agent_id

        return node

    def update_status(self, agent_id, status, tool=None, tool_desc=""):
        if agent_id in self.agents:
            agent = self.agents[agent_id]
            agent.status = status
            agent.current_tool = tool
            agent.tool_description = tool_desc
            agent.last_activity = datetime.now()

    def update_tokens(self, agent_id, tokens_in=0, tokens_out=0):
        if agent_id in self.agents:
            self.agents[agent_id].tokens_in += tokens_in
            self.agents[agent_id].tokens_out += tokens_out

    def remove_agent(self, agent_id):
        if agent_id in self.agents:
            agent = self.agents[agent_id]
            if agent.parent_id and agent.parent_id in self.agents:
                parent = self.agents[agent.parent_id]
                parent.children = [c for c in parent.children if c != agent_id]
            del self.agents[agent_id]

    def get_total_tokens(self):
        total_in = sum(a.tokens_in for a in self.agents.values())
        total_out = sum(a.tokens_out for a in self.agents.values())
        return total_in, total_out

    def get_active_count(self):
        return sum(1 for a in self.agents.values() if a.status in ("running", "thinking", "tool_call"))


def generate_demo_tree():
    """Create a realistic demo agent tree for display."""
    tree = AgentTree()

    # Main agent
    main = tree.add_agent("main-001", "main", task="Implementing CLI monitoring dashboard")
    main.tokens_in = random.randint(25000, 80000)
    main.tokens_out = random.randint(10000, 40000)
    main.status = "running"
    main.current_tool = "Edit"
    main.tool_description = "Editing dashboard.py"
    main.start_time = datetime.now() - timedelta(minutes=random.randint(5, 30))
    main.progress_pct = random.randint(30, 80)

    # Explorer sub-agent
    explore = tree.add_agent("explore-001", "Explore", parent_id="main-001", task="Searching codebase structure")
    explore.tokens_in = random.randint(5000, 20000)
    explore.tokens_out = random.randint(2000, 10000)
    explore.status = "tool_call"
    explore.current_tool = "Grep"
    explore.tool_description = "Searching for 'token' in *.py"
    explore.start_time = datetime.now() - timedelta(minutes=random.randint(1, 10))
    explore.progress_pct = random.randint(40, 90)

    # General purpose sub-agent
    gp = tree.add_agent("gp-001", "general-purpose", parent_id="main-001", task="Running tests and validation")
    gp.tokens_in = random.randint(8000, 25000)
    gp.tokens_out = random.randint(3000, 12000)
    gp.status = "thinking"
    gp.start_time = datetime.now() - timedelta(minutes=random.randint(1, 8))
    gp.progress_pct = random.randint(10, 60)

    # Nested sub-agent under general purpose
    test = tree.add_agent("test-001", "test-runner", parent_id="gp-001", task="Running unit tests")
    test.tokens_in = random.randint(2000, 8000)
    test.tokens_out = random.randint(1000, 4000)
    test.status = "tool_call"
    test.current_tool = "Bash"
    test.tool_description = "python -m pytest tests/"
    test.start_time = datetime.now() - timedelta(minutes=random.randint(0, 5))
    test.progress_pct = random.randint(50, 95)

    # Planner sub-agent
    plan = tree.add_agent("plan-001", "Plan", parent_id="main-001", task="Designing API architecture")
    plan.tokens_in = random.randint(3000, 12000)
    plan.tokens_out = random.randint(1500, 6000)
    plan.status = "completed"
    plan.start_time = datetime.now() - timedelta(minutes=random.randint(5, 15))
    plan.progress_pct = 100

    return tree
