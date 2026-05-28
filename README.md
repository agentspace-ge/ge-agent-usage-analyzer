# Agent Usage Analyzer

This script analyzes the usage of agents configured in your Vertex AI Search and Conversation (Discovery Engine) application. It lists all available agents and retrieves their last known activity from Google Cloud Logging.

## How It Works

1. **Fetch Agents**: The script queries the Discovery Engine API (`discoveryengine.googleapis.com`) to list all agents configured under a specific Application ID (`APP_ID`) and Region (`REGION`).
2. **Parse Agent Information**: It uses `jq` to parse the response and extract the short name (Agent ID) and display name for each agent.
3. **Query Activity Logs**: For each agent, it queries Cloud Logging (`gcloud logging read`) to find the most recent log entry containing the agent's short name.
4. **Report Results**: It outputs a formatted table showing the Agent ID, Display Name, and the timestamp of the last recorded usage (or a message indicating no usage was found in the current log retention window).

## Prerequisites

Ensure the following tools are installed and configured on your system:

*   **Google Cloud SDK (`gcloud` CLI)**: Installed and authenticated.
    ```bash
    gcloud auth login
    ```
*   **`jq`**: A command-line JSON processor.
    *   On macOS (using Homebrew): `brew install jq`
    *   On Linux (Debian/Ubuntu): `sudo apt-get install jq`
*   **`curl`**: Used to perform HTTP requests.

## Configuration

Open `check_agents.sh` and configure the variables in the **Configuration** section at the top of the file:

```bash
# Configuration
PROJECT_ID="your-gcp-project-id"
APP_ID="your-vertex-ai-app-id"
REGION="your-region" # e.g., "global", "us-central1"
```

## Usage

1. Make the script executable:
   ```bash
   chmod +x check_agents.sh
   ```

2. Run the script:
   ```bash
   ./check_agents.sh
   ```

## Example Output

```text
Fetching agents...

AGENT ID                       | DISPLAY NAME                   | LAST USED DATE
------------------------------ | ------------------------------ | ------------------------------
deep_research                  | Deep Researcher Agent          | 2026-05-22T10:30:00Z
customer_support               | Support Assistant              | No usage in current log window
```
