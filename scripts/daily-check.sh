#!/bin/zsh
# Daily job check. Searches and drafts only; the agent gets no tools that can send anything.
# Usage: JOB_HUNT_DIR=~/job-hunt ./daily-check.sh
JOB_HUNT_DIR="${JOB_HUNT_DIR:-$HOME/job-hunt}"
CLAUDE_BIN="${CLAUDE_BIN:-$HOME/.local/bin/claude}"
REPORT_LANG="${REPORT_LANG:-English}"

cd "$JOB_HUNT_DIR" || exit 1
mkdir -p reports
day=$(date +%F)
out="reports/$day.md"
tmp="reports/.$day.tmp"

# Read access to the job-hunt folder and agent files; edits only to the tracking files.
# JOB_HUNT_DIR must be an absolute path. The extra slash is needed: in permission rules, //path is absolute.
allowed="Read(/$JOB_HUNT_DIR/**),Read(~/.claude/agents/**),Edit(/$JOB_HUNT_DIR/seen.md),Edit(/$JOB_HUNT_DIR/applications.md),Edit(/$JOB_HUNT_DIR/upwork-seen.md),WebSearch,WebFetch"
allowed+=",mcp__upwork__upwork__list_accounts,mcp__upwork__upwork__get_tool_help,mcp__upwork__upwork__find_jobs,mcp__upwork__upwork__get_freelancer_dashboard,mcp__upwork__upwork__list_freelancer_proposals"
allowed+=",mcp__claude_ai_Gmail__search_threads,mcp__claude_ai_Gmail__get_thread"

"$CLAUDE_BIN" -p "Do today's job check. Today is $day. JOB_HUNT_DIR is $JOB_HUNT_DIR. Write the report in $REPORT_LANG, but keep drafts in the language of the job post." \
  --agent job-hunter --permission-mode default \
  --allowedTools "$allowed" \
  < /dev/null > "$tmp" 2> reports/last-error.log
code=$?

if [ $code -eq 0 ] && [ -s "$tmp" ]; then
  mv "$tmp" "$out"
  osascript -e "display notification \"New report in $out\" with title \"Jobs for today\""
else
  echo "$(date) exit $code" >> reports/last-error.log
  osascript -e 'display notification "Job check failed. See reports/last-error.log" with title "Jobs for today"'
fi
exit $code
