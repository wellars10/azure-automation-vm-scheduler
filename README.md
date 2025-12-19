## Azure Automation – VM Start/Stop Scheduler
## Overview
This project demonstrates a real-world enterprise automation scenario using "Azure Automation" and "PowerShell".
Virtual Machines are automatically started and stopped based on schedules and tags to optimize cloud costs.

## Key Concepts
- Azure Automation Account
- PowerShell Runbooks
- Managed Identity (no credentials)
- RBAC (Least Privilege)
- Tag-based automation
- Log Analytics monitoring
- Enterprise scheduling

## Architecture

##  How it Works
- VMs tagged with `AutoSchedule=true` are targeted
- Runbook runs on schedules:
  - **Start** at 08:00
  - **Stop** at 20:00
- Managed Identity authenticates securely
- Logs are sent to Log Analytics
- Alerts can be configured for failures

##  Prerequisites
- Azure Subscription
- Azure Automation Account
- Virtual Machines
- Log Analytics Workspace
- RBAC permissions

## Runbook Parameters
| Name | Description |
|----|----|
| Action | Start or Stop |
| ResourceGroup | Optional filter |
| TagName | AutoSchedule |
| TagValue | true |

##  Runbook Script
See: `runbooks/vm-start-stop-by-tag.ps1`

## Skills Demonstrated
- Azure VM lifecycle automation
- PowerShell scripting
- Secure identity management
- Monitoring and alerting
- Cost optimization


