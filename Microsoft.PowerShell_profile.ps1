# Oh My Posh prompt (cached for fast startup)
$ompCache = "$HOME/.config/oh-my-posh/init.ps1"
$ompConfig = "$HOME/.config/oh-my-posh/theme.omp.json"
if (-not (Test-Path $ompCache) -or
    (Get-Item $ompConfig).LastWriteTime -gt (Get-Item $ompCache).LastWriteTime) {
    oh-my-posh init pwsh --config $ompConfig | Set-Content $ompCache
}
. $ompCache

# PSReadLine - autosuggestions & syntax colors
$psrlVersion = (Get-Module PSReadLine).Version
if ($psrlVersion -ge [version]"2.2.0") {
    Set-PSReadLineOption -PredictionSource History
    Set-PSReadLineOption -PredictionViewStyle InlineView
}
Set-PSReadLineOption -Colors @{
    Command   = '#57C7FF'
    Parameter = '#9AEDFE'
    String    = '#F3F99D'
    Comment   = '#808080'
    Error     = '#FF5C57'
    Keyword   = '#FF6AC1'
    Operator  = '#F1F1F0'
    Variable  = '#00FF33'
}
