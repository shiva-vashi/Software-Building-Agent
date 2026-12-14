<#
.SYNOPSIS
	Installs (or removes) the Software Building Orchestrator custom agent into the Visual Studio /
	Copilot and Claude Code user-level agents folders so it is available across ALL solutions.

.DESCRIPTION
	Targets THREE agent-discovery locations:
	  - %USERPROFILE%\.copilot\agents  (Visual Studio / Copilot)
	  - %USERPROFILE%\.github\agents   (GitHub Copilot Chat)
	  - %USERPROFILE%\.claude\agents   (Claude Code)

	For Copilot / GitHub locations it:
	  1. Copies the agent definition FLAT as software-building-orchestrator.agent.md
	  2. Copies the agent-team/ folder into a sibling subfolder
	  3. Rewrites the agent's resource references to point into that subfolder

	For Claude Code it:
	  1. Copies the agent-team/ folder into a sibling subfolder
	  2. Generates a Claude-format agent file (software-building-orchestrator.md) from the
	     same agent definition, with Claude frontmatter and absolute resource paths

	Feature outputs are written to the user's current workspace, never to the installed copy.
	An installed agent-team\config.local.json is kept when reinstalling.

.PARAMETER Uninstall
	Removes the previously installed agent file and resource folder.

.PARAMETER Target
	Install to a specific target only: Copilot, Claude, or All (default).

.EXAMPLE
	.\Install-Agent.ps1
	Installs the agent for the current Windows user to all targets.

.EXAMPLE
	.\Install-Agent.ps1 -Target Claude
	Installs the agent to Claude Code only.

.EXAMPLE
	.\Install-Agent.ps1 -Uninstall
	Removes the globally installed agent from all targets.
#>
[CmdletBinding()]
param(
	[switch]$Uninstall,

	[ValidateSet('All', 'Copilot', 'Claude')]
	[string]$Target = 'All'
)

$ErrorActionPreference = 'Stop'

$agentName           = 'software-building-orchestrator'
$agentFileName       = "$agentName.agent.md"
$claudeAgentFileName = "$agentName.md"
$resourceDir         = 'SoftwareBuildingAgent'
$source              = $PSScriptRoot
$repoRoot            = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$resourceNames       = @('agent-team')
$localConfigName     = 'config.local.json'

# Copilot / GitHub agent discovery locations
$copilotRoots = @(
	Join-Path $env:USERPROFILE '.copilot\agents'
	Join-Path $env:USERPROFILE '.github\agents'
)

# Claude Code agent discovery location
$claudeRoot = Join-Path $env:USERPROFILE '.claude\agents'

# ---------- helpers ----------

function Remove-AgentFrom {
	param([string]$AgentsRoot, [string]$FileName)
	$agentDest    = Join-Path $AgentsRoot $FileName
	$resourceDest = Join-Path $AgentsRoot $resourceDir
	$touched = $false
	if (Test-Path $agentDest)    { Remove-Item -Path $agentDest    -Force;          Write-Host "Removed: $agentDest"    -ForegroundColor Yellow; $touched = $true }
	if (Test-Path $resourceDest) { Remove-Item -Path $resourceDest -Recurse -Force; Write-Host "Removed: $resourceDest" -ForegroundColor Yellow; $touched = $true }
	return $touched
}

function Install-ResourcesTo {
	param([string]$AgentsRoot)
	$resourceDest = Join-Path $AgentsRoot $resourceDir
	if (-not (Test-Path $AgentsRoot)) {
		New-Item -ItemType Directory -Force -Path $AgentsRoot | Out-Null
		Write-Host "Created agents root: $AgentsRoot" -ForegroundColor DarkGray
	}
	# Keep the user's installed overrides across reinstalls; they win over the repo's copy.
	$localConfig = Join-Path $resourceDest "agent-team\$localConfigName"
	$savedConfig = $null
	if (Test-Path $localConfig) { $savedConfig = Get-Content -Path $localConfig -Raw }
	if (Test-Path $resourceDest) { Remove-Item -Path $resourceDest -Recurse -Force }
	New-Item -ItemType Directory -Force -Path $resourceDest | Out-Null
	foreach ($name in $resourceNames) {
		Copy-Item -Path (Join-Path $repoRoot $name) -Destination $resourceDest -Recurse -Force
	}
	if ($null -ne $savedConfig) {
		Set-Content -Path $localConfig -Value $savedConfig -Encoding UTF8 -NoNewline
		Write-Host "Kept existing: $localConfig" -ForegroundColor DarkGray
	}
	return $resourceDest
}

# Points every `agent-team/... reference at the installed copy. Workspace paths are
# written as <output-folder>/... in the agent file, so they are left alone.
function Convert-ResourcePaths {
	param([string]$Text, [string]$ResourceDest)
	foreach ($name in $resourceNames) {
		$Text = $Text.Replace("``$name/", "``$ResourceDest\$name\")
	}
	return $Text
}

# Splits the agent file into its frontmatter description and its body.
function Split-AgentFile {
	param([string]$Text)
	$match = [regex]::Match($Text, '(?s)\A---\r?\n(.*?)\r?\n---\r?\n(.*)\z')
	if (-not $match.Success) { throw "Agent definition has no frontmatter: $agentSource" }
	$descMatch = [regex]::Match($match.Groups[1].Value, '(?m)^description:\s*(.+)$')
	if (-not $descMatch.Success) { throw "Agent definition has no description: $agentSource" }
	return @{ Description = $descMatch.Groups[1].Value.Trim(); Body = $match.Groups[2].Value }
}

# ---------- uninstall ----------

if ($Uninstall) {
	$removed = $false
	if ($Target -in 'All', 'Copilot') {
		foreach ($root in $copilotRoots) {
			if (Remove-AgentFrom -AgentsRoot $root -FileName $agentFileName) { $removed = $true }
		}
	}
	if ($Target -in 'All', 'Claude') {
		if (Remove-AgentFrom -AgentsRoot $claudeRoot -FileName $claudeAgentFileName) { $removed = $true }
	}
	if (-not $removed) { Write-Host 'Nothing to remove.' -ForegroundColor Yellow }
	return
}

# ---------- validate sources ----------

foreach ($name in $resourceNames) {
	if (-not (Test-Path (Join-Path $repoRoot $name))) {
		throw "Required folder not found: $(Join-Path $repoRoot $name)"
	}
}

$agentSource = Join-Path $source $agentFileName
if (-not (Test-Path $agentSource)) {
	throw "Agent definition not found: $agentSource"
}
$agentSourceText = Get-Content -Path $agentSource -Raw

# ---------- install: Copilot / GitHub ----------

if ($Target -in 'All', 'Copilot') {
	foreach ($agentsRoot in $copilotRoots) {
		$agentDest    = Join-Path $agentsRoot $agentFileName
		$resourceDest = Install-ResourcesTo -AgentsRoot $agentsRoot

		if (Test-Path $agentDest) { Remove-Item -Path $agentDest -Force }

		$agentText = Convert-ResourcePaths -Text $agentSourceText -ResourceDest $resourceDest
		Set-Content -Path $agentDest -Value $agentText -Encoding UTF8

		$fileCount = (Get-ChildItem -Path $resourceDest -Recurse -File | Measure-Object).Count + 1
		Write-Host ''
		Write-Host "Installed to: $agentsRoot (Copilot)" -ForegroundColor Green
		Write-Host "  Agent     : $agentDest"
		Write-Host "  Resources : $resourceDest ($fileCount files total)"
	}
}

# ---------- install: Claude Code ----------

if ($Target -in 'All', 'Claude') {
	$resourceDest = Install-ResourcesTo -AgentsRoot $claudeRoot
	$claudeDest   = Join-Path $claudeRoot $claudeAgentFileName

	if (Test-Path $claudeDest) { Remove-Item -Path $claudeDest -Force }

	# Build the Claude agent file from the same definition: Claude frontmatter + rewritten body.
	$parts = Split-AgentFile -Text $agentSourceText
	$body  = Convert-ResourcePaths -Text $parts.Body -ResourceDest $resourceDest
	$claudeAgent = @"
---
name: $agentName
description: >
  $($parts.Description)
tools:
  - Read
  - Edit
  - Write
  - Glob
  - Grep
  - Bash
  - Agent
---
$body
"@

	Set-Content -Path $claudeDest -Value $claudeAgent -Encoding UTF8

	$fileCount = (Get-ChildItem -Path $resourceDest -Recurse -File | Measure-Object).Count + 1
	Write-Host ''
	Write-Host "Installed to: $claudeRoot (Claude Code)" -ForegroundColor Green
	Write-Host "  Agent     : $claudeDest"
	Write-Host "  Resources : $resourceDest ($fileCount files total)"
}

# ---------- done ----------

Write-Host ''
$tips = @()
if ($Target -in 'All', 'Copilot') { $tips += "Copilot: restart VS / VS Code, then pick '$agentName' from the agent list" }
if ($Target -in 'All', 'Claude')  { $tips += "Claude Code: use '$agentName' as an agent type or ask Claude to 'use the software building orchestrator agent'" }
$tips | ForEach-Object { Write-Host "  $_" -ForegroundColor Cyan }
