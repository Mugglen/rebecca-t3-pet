param([ValidateSet('live','demo')][string]$Mode='live',[string]$ConfigPath='', [switch]$SmokeTest, [int]$SmokeSeconds=2, [ValidateRange(0,600)][int]$AutoCloseSeconds=0)
$ErrorActionPreference='Stop'
$root=[IO.Path]::GetDirectoryName($PSScriptRoot)
try {
    if ([IO.Path]::GetPathRoot([IO.Path]::GetFullPath($root)) -ine 'D:\') { throw 'Rebecca must run from a D: project directory.' }
    $runtimeTemp=[IO.Path]::Combine($root,'tmp','runtime')
    [void][IO.Directory]::CreateDirectory($runtimeTemp)
    $env:TEMP=$runtimeTemp
    $env:TMP=$runtimeTemp
    $env:PSModuleAnalysisCachePath=[IO.Path]::Combine($runtimeTemp,'PowerShellModuleCache')
    Import-Module (Join-Path $root 'app\Desktop.psm1') -Force
    $root=Assert-RebeccaOutputRoot $root
    $config=Read-RebeccaConfig $root $ConfigPath
    & (Join-Path $root 'app\Pet.ps1') -ProjectRoot $root -Config $config -Mode $Mode -SmokeTest:$SmokeTest -SmokeSeconds $SmokeSeconds -AutoCloseSeconds $AutoCloseSeconds
} catch {
    $message=$_.Exception.Message
    if($SmokeTest){throw}
    Add-Type -AssemblyName PresentationFramework
    [Windows.MessageBox]::Show(('桌宠未能启动。'+[Environment]::NewLine+$message+[Environment]::NewLine+'请检查 config.local.json 与 README。'),'T3 桌宠')|Out-Null
    exit 1
}
