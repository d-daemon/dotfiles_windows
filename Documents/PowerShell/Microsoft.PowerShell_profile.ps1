# PowerShell Profile

# Modules
Import-Module "C:\Users\arman\Desktop\GitHub\dotfile\powershell\modules\alias-module.psm1"
Import-Module "C:\Users\arman\Desktop\GitHub\dotfile\powershell\modules\bat-module.psm1"
Import-Module PSReadLine

# Tool initialization
# Initialize prompt-modifying tools before mise so mise can wrap the final prompt function
(& starship init powershell) | Out-String | Invoke-Expression
(& zoxide init powershell) | Out-String | Invoke-Expression
(& mise activate pwsh) | Out-String | Invoke-Expression

# Completions (deferred until idle)
Register-EngineEvent -SourceIdentifier PowerShell.OnIdle -Action {
    Unregister-Event -SubscriptionId $EventSubscriber.SubscriptionId

    function Register-NativeCompletion {
        param([string]$Command, [string[]]$Arguments)

        if (-not (Get-Command $Command -CommandType Application -ErrorAction SilentlyContinue)) {
            Write-Warning "Cannot load completions: $Command is not on PATH."
            return
        }

        $script = & $Command @Arguments | Out-String
        if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($script)) {
            Write-Warning "Cannot load completions: $Command $Arguments failed (exit code $LASTEXITCODE)."
            return
        }

        Invoke-Expression $script
    }

    $miseCompletion = 'C:\Users\arman\AppData\Local\PowerShell\completions\mise.ps1'
    if (Test-Path -LiteralPath $miseCompletion) {
        . $miseCompletion
    } else {
        Write-Warning "Cannot load mise completions: $miseCompletion not found."
    }

    # Register-NativeCompletion register-python-argcomplete @('--shell', 'powershell', 'pipx')
    Register-NativeCompletion ruff @('generate-shell-completion', 'powershell')
    # Register-NativeCompletion ty @('generate-shell-completion', 'powershell')
    Register-NativeCompletion fd @('--gen-completions', 'powershell')
    Register-NativeCompletion rg @('--generate', 'complete-powershell')
    Register-NativeCompletion bat @('--completion', 'ps1')
    Register-NativeCompletion uv @('generate-shell-completion', 'powershell')
    Register-NativeCompletion rustup @('completions', 'powershell', 'rustup')

    $zoxideExecutable = if (Get-Command mise -CommandType Application -ErrorAction SilentlyContinue) {
        & mise which zoxide 2>$null
    } else {
        (Get-Command zoxide -CommandType Application -ErrorAction SilentlyContinue |
            Select-Object -First 1).Source
    }

    if ($zoxideExecutable -and (Test-Path -LiteralPath $zoxideExecutable)) {
        $zoxideCompletion = Join-Path (Split-Path -Parent $zoxideExecutable) 'completions\_zoxide.ps1'
        if (Test-Path -LiteralPath $zoxideCompletion) {
            . $zoxideCompletion
        } else {
            Write-Warning "Cannot load zoxide completions: $zoxideCompletion not found."
        }
    } else {
        Write-Warning 'Cannot locate zoxide to load its completions.'
    }
} | Out-Null

# PSReadLine
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
Set-PSReadLineOption -PredictionSource HistoryAndPlugin
Set-PSReadLineOption -PredictionViewStyle ListView