# Called by windows.sh: starts the game as a player does (picked in an Explorer window, Enter), goes through its menus with
# the Enter key, tells second by second whether the screen moves and whether the game is in front of the other windows, takes
# a picture of the screen at each step, and closes the game's window at the end.
# (environment: N its name, E the game's file, O the folder for the pictures, T the seconds at each step: "40 40 60 60")
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace W -Name U -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, int[] r);
[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
[DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, UIntPtr e);
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr h, int n);
'@
[void][W.U]::SetProcessDPIAware()
$who = $env:N; $to = $env:O; $secs = $env:T.Split(' ') | ForEach-Object { [int]$_ }

function Screen {
	$b = [System.Windows.Forms.SystemInformation]::VirtualScreen
	$i = New-Object System.Drawing.Bitmap $b.Width, $b.Height
	$g = [System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size); $g.Dispose()
	return $i
}
# a grid of the screen's pixels
function Grid {
	$i = Screen; $o = New-Object System.Collections.Generic.List[int]
	for ($y = 60; $y -lt $i.Height - 60; $y += 22) { for ($x = 60; $x -lt $i.Width - 60; $x += 28) { $o.Add($i.GetPixel($x, $y).ToArgb()) } }
	$i.Dispose(); return , $o.ToArray()
}
# a picture of the whole screen (a small one too, for the log); tells how many colours a coarse look finds in it (a game that
# draws nothing shows one or two)
function Shot([string]$name) {
	$i = Screen; $i.Save("$to\${who}-${name}.png", [System.Drawing.Imaging.ImageFormat]::Png)
	$s = New-Object System.Drawing.Bitmap $i, ([int]800), ([int](800 * $i.Height / $i.Width)); $e = New-Object System.Drawing.Imaging.EncoderParameters 1
	$e.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]72)
	$s.Save("$to\${who}-${name}.jpg", ([System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }), $e); $s.Dispose(); $i.Dispose()
	$c = @{}; foreach ($k in (Grid)) { $c[$k] = 1 }; return $c.Count
}
# whose window is in front of the others: a program's name and number
function Front {
	$q = [uint32]0; [void][W.U]::GetWindowThreadProcessId([W.U]::GetForegroundWindow(), [ref]$q)
	$p = Get-Process -Id $q -ErrorAction SilentlyContinue
	if ($null -eq $p -or $q -eq 0) { return 'nothing' }; return "$($p.ProcessName) $q"
}
# the game picked in an Explorer window that a mouse has been clicked on, and Enter: so Windows takes it for the player's own
# doing. (Now and then the first Enter of a session goes nowhere: tried again, and at last opened as the window's menu does)
function Start-AsPlayer {
	$dir = Split-Path $env:E; $x = $null
	Start-Process explorer.exe "`"$dir`""
	for ($n = 0; $n -lt 60 -and $null -eq $x; $n++) {
		Start-Sleep -Milliseconds 500
		$x = (New-Object -ComObject Shell.Application).Windows() | Where-Object { $_.FullName -like '*explorer.exe' -and -not $_.Busy -and $_.LocationURL -like '*Yarr07*' } | Select-Object -Last 1
	}
	if ($null -eq $x) { "NOT OK: ${who}: no Explorer window"; return }
	Start-Sleep 2; $file = $x.Document.Folder.ParseName((Split-Path $env:E -Leaf)); $r = New-Object int[] 4
	for ($n = 1; $n -le 4; $n++) {
		[void][W.U]::GetWindowRect([IntPtr]$x.HWND, $r); [void][W.U]::SetForegroundWindow([IntPtr]$x.HWND)
		[void][W.U]::SetCursorPos([int](($r[0] + $r[2]) / 2), $r[1] + 14); [W.U]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); [W.U]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
		Start-Sleep 1
		# another window lay over Explorer's and took the click, as it would the Enter (the machine's own terminal, at 1.108.0's
		# second start: then the game was not started by a player's key, and Windows left it behind): put away, as a player would
		$g = Front; if (-not $g.StartsWith('explorer ')) { "${who}: $g lay over the Explorer window, put away"; [void][W.U]::ShowWindowAsync([W.U]::GetForegroundWindow(), 6); Start-Sleep 1; continue }
		$x.Document.SelectItem($file, 29); Start-Sleep 1   # (picked, alone, in sight, the keys' own)
		$script:first = Front; $script:clock = [Diagnostics.Stopwatch]::StartNew(); [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
		for ($k = 0; $k -lt 40; $k++) { if (Get-Process Yarr07 -ErrorAction SilentlyContinue) { return }; Start-Sleep -Milliseconds 100 }
	}
	"${who}: opened by the window's menu, not by Enter"; $script:first = Front; $script:clock = [Diagnostics.Stopwatch]::StartNew(); $file.InvokeVerb('open')
}
# the game's process, once it has a window (it may just be starting itself again)
function Game([int]$wait) {
	for ($n = 0; $n -le $wait; $n++) {
		$p = Get-Process Yarr07 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Sort-Object StartTime | Select-Object -Last 1
		if ($null -ne $p) { return $p }
		Start-Sleep 1
	}
}
# what the screen does for so many seconds: "moves", "a little" (a clock, a light), "still", "stuck" (the window does not
# answer: the game is at work on something), "gone", each with the seconds it lasted; "behind": another window is in front
function Watch([int]$secs) {
	$t = [Diagnostics.Stopwatch]::StartNew(); $was = Grid; $said = @(); $now = ''; $from = 0
	while ($t.Elapsed.TotalSeconds -lt $secs) {
		Start-Sleep -Milliseconds 700
		$p = Get-Process Yarr07 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -Last 1
		$g = Grid; $d = 0; for ($k = 0; $k -lt $g.Length; $k++) { if ($g[$k] -ne $was[$k]) { $d++ } }; $was = $g
		$w = if ($null -eq $p) { 'gone' } elseif (-not $p.Responding) { 'stuck' } elseif ($d -gt $g.Length * 0.04) { 'moves' } elseif ($d -gt 0) { 'a little' } else { 'still' }
		if ($null -ne $p -and -not (Front).StartsWith('Yarr07 ')) { $w += ' behind' }
		if ($w -ne $now) { $s = [int]$t.Elapsed.TotalSeconds; if ($now -ne '') { $said += "$now $($s - $from)" }; $now = $w; $from = $s }
	}
	return ($said + "$now $([int]$t.Elapsed.TotalSeconds - $from)") -join ', '
}

Start-AsPlayer
$t = Get-Date; $c = $script:clock; if ($null -eq $c) { exit }; $f = $script:first; $fs = @("0.0 $f")
while ($c.Elapsed.TotalSeconds -lt 20) { $g = Front; if ($g -ne $f) { $fs += "$($c.Elapsed.TotalSeconds.ToString('0.0')) $g"; $f = $g }; Start-Sleep -Milliseconds 100 }
"${who}: in front (after so many seconds): $($fs -join ', ')"
if ($null -eq (Game 180)) { "NOT OK: ${who}: no window in three minutes"; Get-Process Yarr07 -ErrorAction SilentlyContinue | Stop-Process -Force; exit }
if ((Front).StartsWith('Yarr07 ')) { "ok: ${who}: the game is in front" } else { "NOT OK: ${who}: the game is behind $(Front)" }
$n = 0
foreach ($s in @('title', 'menu', 'brief', 'play')) {
	$p = Game 60; if ($null -eq $p) { "NOT OK: ${who}: gone before $s"; exit }
	if ($s -ne 'title') {
		if (-not (Front).StartsWith('Yarr07 ')) { "${who}: brought to the front before $s" }
		[void][W.U]::SetForegroundWindow($p.MainWindowHandle); Start-Sleep -Milliseconds 500; [System.Windows.Forms.SendKeys]::SendWait('{ENTER}') }
	$m = Watch $secs[$n]; $n++
	$k = Shot $s; $p = Game 60; if ($null -eq $p) { "NOT OK: ${who}: gone at $s"; exit }
	"${who}: ${s}: $k colours on the screen, processor $([int]$p.CPU) s, memory $([int]($p.WorkingSet64 / 1MB)) MB; the screen (seconds): $m"
	if ($k -lt 12) { "NOT OK: ${who}: $s shows next to nothing" }
}
$p = Game 60; if ($null -ne $p) { [void]$p.CloseMainWindow() }
(New-Object -ComObject Shell.Application).Windows() | Where-Object { $_.FullName -like '*explorer.exe' } | ForEach-Object { $_.Quit() }
