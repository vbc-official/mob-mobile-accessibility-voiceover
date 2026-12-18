<#
.SYNOPSIS
PowerShell runner for standalone skill repository mob-mobile-accessibility-voiceover.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/mob-mobile-accessibility-voiceover'
)

$ErrorActionPreference = 'Stop'
$SkillId = '094'
$SkillSlug = 'mob-mobile-accessibility-voiceover'
$RepoUrl = 'https://github.com/vbc-official/mob-mobile-accessibility-voiceover.git'

$RequiredInputs = @(
    @{ Field = 'Platform & Framework'; Detail = 'iOS UIKit/SwiftUI, Android Views/Compose, React Native, or Flutter.' },
    @{ Field = 'Compliance Target'; Detail = 'WCAG 2.1/2.2 AA, ADA/EAA deadlines, or internal accessibility rubric.' },
    @{ Field = 'Critical User Flows'; Detail = 'Onboarding, auth, search, forms, checkout, and media controls.' },
    @{ Field = 'Assistive Tech Scope'; Detail = 'VoiceOver, TalkBack, Switch Control, Dynamic Type, and Reduce Motion.' }
)
$Checklist = @(
    'Accessibility audit report covering labels, contrast, touch targets, and focus order.',
    'Remediated semantic roles, grouped list cards, and modal focus trapping.',
    'Verified 200% Dynamic Type / font-scale layout pass with zero truncation.',
    'Sign-off from physical VoiceOver and TalkBack end-to-end walkthroughs.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Mobile Accessibility Audits for VoiceOver, TalkBack, and Dynamic Type'
            Category = 'Mobile, Desktop & Extensions'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
