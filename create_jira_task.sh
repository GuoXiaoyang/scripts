#!/bin/bash

# Jira Task Creation Script
# Usage: ./create_jira_task.sh -s "summary" -e "epic" [-p project] [-t ticket_id] [--sprint]

# Default values
PROJECT="CRM"
SUMMARY=""
EPIC=""
TICKET_ID=""
ASSIGNEE="$(jira me)"
USE_SPRINT=false
BODY=" "
FEATURE_DOMAINS="Clients & pets"

# Function to display usage
usage() {
    echo "Usage: $0 -s <summary> -e <epic> [-p <project>] [-t <ticket_id>] [--sprint] [-f <feature_domains>]"
    echo "  -s, --summary         Task summary (required)"
    echo "  -e, --epic            Epic ID (required)"
    echo "  -p, --project         Project key (default: CRM)"
    echo "  -t, --ticket          Ticket ID to create split relationship"
    echo "  -f, --feature-domains Feature Domains (e.g., 'Clients & pets')"
    echo "  --sprint              Assign to current active sprint"
    echo "  -h, --help            Show this help message"
    exit 1
}

# Function to check if jira-cli is installed
check_jira_cli() {
    if ! command -v jira &> /dev/null; then
        echo "Error: jira-cli is not installed. Please install it first."
        echo "Visit: https://github.com/ankitpokhrel/jira-cli"
        exit 1
    fi
}

# Function to get current active sprint ID
get_active_sprint() {
    local sprint_info
    sprint_info=$(jira sprint list --state active --plain | grep "active" | head -n1)
    if [ -n "$sprint_info" ]; then
        echo "$sprint_info" | awk '{print $1}'
    else
        echo ""
    fi
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--summary)
            SUMMARY="$2"
            shift 2
            ;;
        -e|--epic)
            EPIC="$2"
            shift 2
            ;;
        -p|--project)
            PROJECT="$2"
            shift 2
            ;;
        -t|--ticket)
            TICKET_ID="$2"
            shift 2
            ;;
        --sprint)
            USE_SPRINT=true
            shift
            ;;
        -f|--feature-domains)
            FEATURE_DOMAINS="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Validate required parameters
if [[ -z "$SUMMARY" ]]; then
    echo "Error: Summary is required"
    usage
fi

if [[ -z "$EPIC" ]]; then
    echo "Error: Epic is required"
    usage
fi

# Check if jira-cli is available
check_jira_cli

# Build the jira create command with optional custom field
CMD="jira issue create --project $PROJECT --summary \"$SUMMARY\" --type Task --assignee \"$ASSIGNEE\" --parent \"$EPIC\" --body \"$BODY\" --no-input"

# Add custom field if provided
if [[ -n "$FEATURE_DOMAINS" ]]; then
    CMD="$CMD --custom Feature-Domains=\"$FEATURE_DOMAINS\""
fi

# print the command
echo "Command: $CMD"

# Create the issue
echo "Creating Jira task..."
echo "Project: $PROJECT"
echo "Summary: $SUMMARY"
echo "Epic: $EPIC"
echo "Assignee: $ASSIGNEE"
if [[ -n "$FEATURE_DOMAINS" ]]; then
    echo "Feature Domains: $FEATURE_DOMAINS"
fi

ISSUE_KEY=$(eval "$CMD" | grep -o '[A-Z][A-Z0-9]*-[0-9]*' | head -n1)

if [[ -z "$ISSUE_KEY" ]]; then
    echo "Error: Failed to create Jira task"
    exit 1
fi

echo "Created task: $ISSUE_KEY"

# Create split relationship if ticket ID is provided
if [[ -n "$TICKET_ID" ]]; then
    echo "Creating split relationship: $TICKET_ID -> $ISSUE_KEY"
    jira issue link "$TICKET_ID" "$ISSUE_KEY" "Issue split" "is split into"
    if [[ $? -eq 0 ]]; then
        echo "Successfully created split relationship"
    else
        echo "Warning: Failed to create split relationship"
    fi
fi

# Add to sprint if requested
if [[ "$USE_SPRINT" == true ]]; then
    SPRINT_ID=$(get_active_sprint)
    if [[ -n "$SPRINT_ID" ]]; then
        echo "Adding task to active sprint: $SPRINT_ID"
        jira sprint add "$SPRINT_ID" "$ISSUE_KEY"
        if [[ $? -eq 0 ]]; then
            echo "Successfully added to sprint"
        else
            echo "Warning: Failed to add task to sprint"
        fi
    else
        echo "Warning: No active sprint found, task created without sprint assignment"
    fi
fi

echo "Task created successfully: $ISSUE_KEY"