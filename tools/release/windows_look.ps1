# Called by windows.sh: goes through the menus of the running game with the Enter key, takes a picture of the screen at each
# step, and closes its window at the end. (environment: N its name, O the folder for the pictures)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace W -Name U -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
[void][W.U]::SetProcessDPIAware()
$who = $env:N; $to = $env:O

# a picture of the whole screen; tells how many colours a coarse look finds in it (a game that draws nothing shows one or two)
function Shot([string]$name) {
	$b = [System.Windows.Forms.SystemInformation]::VirtualScreen
	$i = New-Object System.Drawing.Bitmap $b.Width, $b.Height
	$g = [System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size); $g.Dispose()
	$i.Save("$to\${who}-${name}.png", [System.Drawing.Imaging.ImageFormat]::Png)
	$c = @{}
	for ($y = 60; $y -lt $i.Height - 60; $y += 22) { for ($x = 60; $x -lt $i.Width - 60; $x += 28) { $c[$i.GetPixel($x, $y).ToArgb()] = 1 } }
	$i.Dispose(); return $c.Count
}
# the game's process, once it has a window (it may just be starting itself again)
function Game([int]$wait) {
	for ($n = 0; $n -le $wait; $n++) {
		$p = Get-Process Yarr07 -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Sort-Object StartTime | Select-Object -Last 1
		if ($null -ne $p) { return $p }
		Start-Sleep 1
	}
}

$t = Get-Date
if ($null -eq (Game 180)) { "NOT OK: ${who}: no window in three minutes"; Get-Process Yarr07 -ErrorAction SilentlyContinue | Stop-Process -Force; exit }
"${who}: a window after $([int]((Get-Date) - $t).TotalSeconds) s"
foreach ($s in @(@('title', '', 40), @('menu', '{ENTER}', 40), @('brief', '{ENTER}', 60), @('play', '{ENTER}', 60))) {
	$p = Game 60; if ($null -eq $p) { "NOT OK: ${who}: gone before $($s[0])"; exit }
	if ($s[1] -ne '') { [void][W.U]::SetForegroundWindow($p.MainWindowHandle); Start-Sleep 1; [System.Windows.Forms.SendKeys]::SendWait($s[1]) }
	Start-Sleep $s[2]
	$k = Shot $s[0]; $p = Game 60; if ($null -eq $p) { "NOT OK: ${who}: gone at $($s[0])"; exit }
	"${who}: $($s[0]): $k colours on the screen, processor $([int]$p.CPU) s, memory $([int]($p.WorkingSet64 / 1MB)) MB, answers: $($p.Responding)"
	if ($k -lt 12) { "NOT OK: ${who}: $($s[0]) shows next to nothing" }
}
$p = Game 60; if ($null -ne $p) { [void]$p.CloseMainWindow() }
