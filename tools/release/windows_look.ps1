# Called by windows.sh: goes through the menus of the running game with the Enter key, tells second by second whether the
# screen moves, takes a picture of the screen at each step, and closes the game's window at the end.
# (environment: N its name, O the folder for the pictures, T the seconds at each step: "40 40 60 60")
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace W -Name U -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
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
# the game's process, once it has a window (it may just be starting itself again)
function Game([int]$wait) {
	for ($n = 0; $n -le $wait; $n++) {
		$p = Get-Process Yarr07 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Sort-Object StartTime | Select-Object -Last 1
		if ($null -ne $p) { return $p }
		Start-Sleep 1
	}
}
# what the screen does for so many seconds: "moves", "a little" (a clock, a light), "still", "stuck" (the window does not
# answer: the game is at work on something), "gone", each with the seconds it lasted
function Watch([int]$secs) {
	$t = [Diagnostics.Stopwatch]::StartNew(); $was = Grid; $said = @(); $now = ''; $from = 0
	while ($t.Elapsed.TotalSeconds -lt $secs) {
		Start-Sleep -Milliseconds 700
		$p = Get-Process Yarr07 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -Last 1
		$g = Grid; $d = 0; for ($k = 0; $k -lt $g.Length; $k++) { if ($g[$k] -ne $was[$k]) { $d++ } }; $was = $g
		$w = if ($null -eq $p) { 'gone' } elseif (-not $p.Responding) { 'stuck' } elseif ($d -gt $g.Length * 0.04) { 'moves' } elseif ($d -gt 0) { 'a little' } else { 'still' }
		if ($w -ne $now) { $s = [int]$t.Elapsed.TotalSeconds; if ($now -ne '') { $said += "$now $($s - $from)" }; $now = $w; $from = $s }
	}
	return ($said + "$now $([int]$t.Elapsed.TotalSeconds - $from)") -join ', '
}

$t = Get-Date
if ($null -eq (Game 180)) { "NOT OK: ${who}: no window in three minutes"; Get-Process Yarr07 -ErrorAction SilentlyContinue | Stop-Process -Force; exit }
"${who}: a window after $([int]((Get-Date) - $t).TotalSeconds) s"
$n = 0
foreach ($s in @('title', 'menu', 'brief', 'play')) {
	$p = Game 60; if ($null -eq $p) { "NOT OK: ${who}: gone before $s"; exit }
	if ($s -ne 'title') { [void][W.U]::SetForegroundWindow($p.MainWindowHandle); Start-Sleep -Milliseconds 500; [System.Windows.Forms.SendKeys]::SendWait('{ENTER}') }
	$m = Watch $secs[$n]; $n++
	$k = Shot $s; $p = Game 60; if ($null -eq $p) { "NOT OK: ${who}: gone at $s"; exit }
	"${who}: ${s}: $k colours on the screen, processor $([int]$p.CPU) s, memory $([int]($p.WorkingSet64 / 1MB)) MB; the screen (seconds): $m"
	if ($k -lt 12) { "NOT OK: ${who}: $s shows next to nothing" }
}
$p = Game 60; if ($null -ne $p) { [void]$p.CloseMainWindow() }
