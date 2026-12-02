param([string]$OutputDirectory='')
$ErrorActionPreference='Stop'
Set-StrictMode -Version 2.0
$root=Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $root 'app\Desktop.psm1') -Force
if(-not $OutputDirectory){$OutputDirectory=Join-Path $root ('tmp\desktop-smoke-'+[DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss'))}
$OutputDirectory=Assert-RebeccaOutputRoot $OutputDirectory
[IO.Directory]::CreateDirectory($OutputDirectory)|Out-Null
$env:TEMP=$OutputDirectory;$env:TMP=$OutputDirectory
$path=Join-Path $OutputDirectory 'snapshot.json'
$script:checks=0
function Assert-Test([bool]$Condition,[string]$Message){if(-not $Condition){throw $Message};$script:checks++}
function Write-Snapshot($Value){[IO.File]::WriteAllText($path,($Value|ConvertTo-Json -Depth 8 -Compress),(New-Object Text.UTF8Encoding($false)))}
function New-TestSnapshot {
    return [pscustomobject]@{schema_version=1;observed_at=[DateTimeOffset]::UtcNow.ToString('o');mode='live';state='working';message='正在处理 2 个任务';source=[pscustomobject]@{kind='fixture';version='0.1.11';health='connected'};counts=[pscustomobject]@{working=2;waiting_user=0;pending=1;failed=0};event=$null}
}
$snapshot=New-TestSnapshot;Write-Snapshot $snapshot
$read=Get-RebeccaSnapshot $path 2 'live';Assert-Test ($read.state -eq 'working' -and $read.counts.pending -eq 1) 'Valid live snapshot rejected.'
$snapshot.observed_at=[DateTimeOffset]::UtcNow.AddMinutes(-1).ToString('o');Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'offline') 'Stale status was not marked offline.'
$snapshot=New-TestSnapshot;$snapshot.schema_version=2;Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'Unknown schema accepted.'
$snapshot=New-TestSnapshot;$snapshot.counts.working='2';Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'String count accepted.'
$snapshot=New-TestSnapshot;$snapshot.state='made-up';Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'Unknown state accepted.'
$snapshot=New-TestSnapshot;$snapshot.source.health='disconnected';Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'Disconnected working snapshot accepted.'
$snapshot=New-TestSnapshot;$snapshot.observed_at=[DateTimeOffset]::UtcNow.AddHours(1).ToString('o');Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'Future timestamp accepted.'
$snapshot=New-TestSnapshot;Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'demo').state -eq 'incompatible') 'Live snapshot passed as demo.'
$snapshot.mode='demo';Write-Snapshot $snapshot
Assert-Test ((Get-RebeccaSnapshot $path 2 'demo').mode -eq 'demo') 'Demo snapshot rejected.'
[IO.File]::WriteAllText($path,'{broken')
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'Malformed JSON accepted.'
[IO.File]::WriteAllText($path,('x'*65537))
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'Oversized JSON accepted.'
[IO.File]::WriteAllText($path,((New-TestSnapshot)|ConvertTo-Json -Depth 8),[Text.Encoding]::Unicode)
Assert-Test ((Get-RebeccaSnapshot $path 2 'live').state -eq 'incompatible') 'Non-UTF8 JSON accepted.'
Assert-Test ((Get-RebeccaSnapshot (Join-Path $OutputDirectory 'missing.json') 2 'live').state -eq 'offline') 'Missing file accepted.'
$rejected=$false;try{Assert-RebeccaOutputRoot 'C:\temp\rebecca'|Out-Null}catch{$rejected=$true};Assert-Test $rejected 'C drive output was accepted.'

$config=@{scale=1.0;topmost=$true;project_ids=@()}
$view=New-RebeccaView $root $config 'live'
$view.Paused=$true
try{
    Assert-Test ($view.Frames.Count -eq 6) 'Atlas did not load six frames.'
    Assert-Test ([Windows.Media.RenderOptions]::GetBitmapScalingMode($view.Character) -eq 'HighQuality') 'High quality bitmap scaling was not enabled.'
    Assert-Test ($view.Window.AllowsTransparency -and $view.Window.WindowStyle -eq 'None' -and -not $view.Window.ShowActivated) 'Window properties do not match desktop requirements.'
    $view.Window.Left=-10000;$view.Window.Top=-10000;$view.Window.Show()
    foreach($state in @('idle','working','attention','success','error','stopped','offline','incompatible')){
        $snapshot=New-TestSnapshot;$snapshot.state=$state
        Set-RebeccaVisual $view $snapshot
        Assert-Test ($null -ne $view.Character.Source -and $view.State -eq $state) ('Missing visual for '+$state)
    }
    $snapshot=New-TestSnapshot;Set-RebeccaVisual $view $snapshot
    $view.Window.UpdateLayout()
    $render=New-Object Windows.Media.Imaging.RenderTargetBitmap([int]$view.Window.Width,[int]$view.Window.Height,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $render.Render($view.Window)
    $png=New-Object Windows.Media.Imaging.PngBitmapEncoder;$png.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($render))
    $stream=[IO.File]::Create((Join-Path $OutputDirectory 'desktop-working.png'));try{$png.Save($stream)}finally{$stream.Dispose()}
    Set-RebeccaSize $view 2;Assert-Test ($view.Scale -eq 1.6) 'Maximum scale not clamped.'
    Set-RebeccaSize $view 0.1;Assert-Test ($view.Scale -eq 0.6) 'Minimum scale not clamped.'
    Reset-RebeccaPosition $view
    $settingsPath=Join-Path $OutputDirectory 'settings.json';Save-RebeccaViewState $view $settingsPath
    Restore-RebeccaViewState $view $settingsPath
    Assert-Test ([IO.File]::Exists($settingsPath)) 'View preferences not saved.'
    $legacy = Get-Content -Raw -Encoding UTF8 $settingsPath | ConvertFrom-Json
    $legacy.PSObject.Properties.Remove('character')
    $legacy.scale=1.2
    [IO.File]::WriteAllText($settingsPath, ($legacy | ConvertTo-Json))
    Restore-RebeccaViewState $view $settingsPath
    Assert-Test ($view.CharacterId -eq 'rebecca' -and $view.Scale -eq 1.2) 'Preferences from before character selection were not restored.'
    $characterMenu = New-RebeccaCharacterMenu $view $settingsPath
    Assert-Test (($characterMenu.Items.Tag -join ',') -eq 'rebecca,louise,ju-fufu,maomao') 'Character menu is incomplete.'
    foreach ($item in $characterMenu.Items) {
        # Fail directly on a missing package before exercising the interactive error dialog.
        Set-RebeccaCharacter $view $item.Tag
        Assert-Test ($view.Frames.Count -eq 6 -and $null -ne $view.WorkingAnimation) ("Incomplete assets for " + $item.Tag)
    }
    $view.Paused=$false; Set-RebeccaAnimation $view
    $oldClock=$view.WorkingClock
    $characterMenu.Items[1].RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.MenuItem]::ClickEvent))
    Assert-Test ($view.CharacterId -eq 'louise' -and $view.State -eq 'working' -and $view.Scale -eq 1.2) 'Switch did not preserve state and scale.'
    Assert-Test ($null -ne $view.WorkingClock -and -not [object]::ReferenceEquals($oldClock,$view.WorkingClock)) 'Switch did not replace the working animation.'
    Assert-Test (@($characterMenu.Items | Where-Object IsChecked).Count -eq 1 -and $characterMenu.Items[1].IsChecked) 'Menu did not mark the selected character.'
    Set-RebeccaCharacter $view 'rebecca'
    Restore-RebeccaViewState $view $settingsPath
    Assert-Test ($view.CharacterId -eq 'louise' -and $null -ne $view.WorkingClock) 'Menu choice did not survive restoring settings.'
    $view.Paused=$true; Set-RebeccaAnimation $view
    Set-RebeccaCharacter $view 'ju-fufu'
    Assert-Test ($null -eq $view.WorkingClock -and [object]::ReferenceEquals($view.Character.Source,$view.Frames['working'])) 'Switching while paused lost the static pose.'
    $snapshot.state='incompatible'; Set-RebeccaVisual $view $snapshot
    Set-RebeccaCharacter $view 'maomao'
    Assert-Test ([object]::ReferenceEquals($view.Character.Source,$view.Frames['offline'])) 'Incompatible state left the previous character on screen.'
}finally{$view.Window.Close()}
$animationResult=& (Join-Path $PSScriptRoot 'Test-Animation.ps1') -OutputDirectory (Join-Path $OutputDirectory 'animation') -PassThru
$topmostResult=& (Join-Path $PSScriptRoot 'Test-Topmost.ps1') -OutputDirectory (Join-Path $OutputDirectory 'topmost') -PassThru
# Exercise the production interaction loop, including the case where no
# worker snapshot exists yet. A heartbeat must not require collector I/O.
$fixture=[Windows.Window]::new()
$shared=[hashtable]::Synchronized(@{Pinned=$false;Ended=$false;Packet=$null})
$seen=[Collections.Generic.List[string]]::new()
try {
    Add-Type -Path (Join-Path $root 'app\PetDispatcher.cs') -ReferencedAssemblies @([Windows.Window].Assembly.Location,[Windows.Input.Mouse].Assembly.Location,[Windows.Threading.Dispatcher].Assembly.Location,'System.Xaml')
    $refresh=[EventHandler]{
        if ($shared.Stale) { $seen.Add('stale') } else { $seen.Add($shared.DisplayPacket.DisplayKey) }
    }.GetNewClosure()
    $timer=[RebeccaPet.PetDispatcher]::Attach($fixture,$shared,$refresh)
    $timer.Interval=[TimeSpan]::FromMilliseconds(25)
    $fixture.Left=-10000;$fixture.Top=-10000;$fixture.ShowActivated=$false;$fixture.ShowInTaskbar=$false;$fixture.Show()
    function Pump-InputFixture {
        $frame=[Windows.Threading.DispatcherFrame]::new()
        $end=[Windows.Threading.DispatcherTimer]::new()
        $end.Interval=[TimeSpan]::FromMilliseconds(175)
        $end.Add_Tick({$end.Stop();$frame.Continue=$false}.GetNewClosure())
        $end.Start();[Windows.Threading.Dispatcher]::PushFrame($frame)
    }
    Pump-InputFixture
    Assert-Test ($seen.Count -eq 0) 'Empty monitor ran a UI refresh.'
    $shared.Packet=@{DisplayKey='working';Expires=[DateTime]::UtcNow.AddMinutes(1)}
    Pump-InputFixture
    $shared.Packet=@{DisplayKey='working';Expires=[DateTime]::UtcNow.AddMinutes(1)}
    Pump-InputFixture
    Assert-Test (($seen -join ',') -eq 'working') 'Duplicate packets repeatedly entered PowerShell on the UI thread.'
    $shared.Packet=@{DisplayKey='working';Expires=[DateTime]::UtcNow.AddMinutes(-1)}
    Pump-InputFixture
    Assert-Test (($seen -join ',') -eq 'working,stale') 'A stalled worker left an expired state visible.'
    $shared.Packet=@{DisplayKey='working';Expires=[DateTime]::UtcNow.AddMinutes(1)}
    Pump-InputFixture
    Assert-Test (($seen -join ',') -eq 'working,stale,working') 'A resumed worker did not refresh the pet.'
} finally { $fixture.Close() }
$result=[ordered]@{checks=$script:checks;animation_checks=$animationResult.checks;topmost_checks=$topmostResult.checks;result='passed';mode='synthetic';render=(Join-Path $OutputDirectory 'desktop-working.png');manual_validation='Multi-monitor DPI, pointer hit testing, drag, long idle periods and visual polish remain manual.'}
[IO.File]::WriteAllText((Join-Path $OutputDirectory 'result.json'),($result|ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
$result|ConvertTo-Json
