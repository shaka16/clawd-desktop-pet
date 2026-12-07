$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$script:paused = $false
$script:direction = 1
$script:state = 'Walk'
$script:elapsed = 0.0
$script:duration = 2.5
$script:x = 0.0
$random = [Random]::new()
$clock = [Diagnostics.Stopwatch]::StartNew()
$clear = [Drawing.Color]::Magenta

$form = [Windows.Forms.Form]::new()
$form.Text = 'Clawd'
$form.FormBorderStyle = 'None'
$form.StartPosition = 'Manual'
$form.ShowInTaskbar = $false
$form.TopMost = $true
$form.AutoScaleMode = 'None'
$form.ClientSize = [Drawing.Size]::new(102, 90)
$form.BackColor = $clear
$form.TransparencyKey = $clear
$buffered = [Windows.Forms.Control].GetProperty(
    'DoubleBuffered', [Reflection.BindingFlags]'Instance, NonPublic')
$buffered.SetValue($form, $true, $null)

$body = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(219, 119, 89))
$shell = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(58, 64, 77))
$spark = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(255, 200, 80))

function Set-Animation([string]$name) {
    $script:state = $name
    $script:elapsed = 0.0
    $script:duration = switch ($name) {
        'Walk' { 2.4 + $random.NextDouble() * 2.0 }
        'Run'  { 1.1 }
        'Hop'  { 1.2 }
        'Spin' { 0.85 }
        'Code' { 7.5 }
        'Think' { 3.0 }
        'Bubble' { 2.9 }
        'Error' { 2.1 }
    }
    $form.Invalidate()
}

$blue = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(100, 158, 205))
$red = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(245, 70, 65))
$foam = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(223, 240, 246))
$ink = [Drawing.Brushes]::Black
$errorFont = [Drawing.Font]::new('Consolas', 11, [Drawing.FontStyle]::Bold)

$menu = [Windows.Forms.ContextMenuStrip]::new()
$codeItem = $menu.Items.Add('Programar ahora')
$thinkItem = $menu.Items.Add('Pensar')
$bubbleItem = $menu.Items.Add('Soplar burbuja')
$errorItem = $menu.Items.Add('Mostrar error')
$pauseItem = $menu.Items.Add('Pausar')
$closeItem = $menu.Items.Add('Cerrar')
$codeItem.Add_Click({
    $script:paused = $false
    $pauseItem.Text = 'Pausar'
    Set-Animation 'Code'
})
function Invoke-Pose([string]$name) {
    $script:paused = $false
    $pauseItem.Text = 'Pausar'
    Set-Animation $name
}
$thinkItem.Add_Click({ Invoke-Pose 'Think' })
$bubbleItem.Add_Click({ Invoke-Pose 'Bubble' })
$errorItem.Add_Click({ Invoke-Pose 'Error' })
$pauseItem.Add_Click({
    $script:paused = -not $script:paused
    $pauseItem.Text = if ($script:paused) { 'Reanudar' } else { 'Pausar' }
})
$closeItem.Add_Click({ $form.Close() })
$form.ContextMenuStrip = $menu

$form.Add_Paint({
    param($sender, $eventArgs)
    $g = $eventArgs.Graphics
    $phase = $script:elapsed
    $facing = $script:direction
    $bob = 0
    $stride = 0
    switch ($script:state) {
        'Walk' { $stride = [int][Math]::Floor($phase * 8) }
        'Run'  { $stride = [int][Math]::Floor($phase * 14); $bob = $stride % 3 }
        'Hop'  { $bob = [int](28 * [Math]::Abs([Math]::Sin($phase * [Math]::PI / 0.6))) }
        'Spin' { $facing = if ([Math]::Floor($phase * 10) % 2 -eq 0) { 1 } else { -1 } }
    }

    if ($script:state -eq 'Code') {
        # Side profile facing the low laptop in the supplied reference.
        $g.FillRectangle($body, 49, 45, 33, 35)
        $g.FillRectangle($body, 39, 57, 43, 20)
        $g.FillRectangle($body, 41, 76, 9, 14)
        $g.FillRectangle($body, 55, 77, 7, 13)
        $g.FillRectangle($body, 69, 77, 8, 13)
        $g.FillRectangle($ink, 55, 52, 5, 5)

        $open = [Math]::Max(0.0, [Math]::Min(1.0,
            [Math]::Min($phase / 0.55, ($script:duration - $phase) / 0.45)))
        $lift = [int][Math]::Round(19 * $open)
        for ($row = 0; $row -lt $lift; $row++) {
            $x = 18 + [int][Math]::Floor($row * 0.7)
            $g.FillRectangle($blue, $x, (86 - $lift + $row), 5, 1)
        }
        $g.FillRectangle($shell, 29, 86, 25, 4)
        $finger = 80 + ([int][Math]::Floor($phase * 12) % 2) * 2
        $g.FillRectangle($body, 36, $finger, 15, 4)
        return
    }

    if ($script:state -eq 'Error') {
        $g.DrawString('ERROR', $errorFont, $red, [single]25, [single]30)
        $g.FillRectangle($body, 15, 78, 72, 12)
        $g.FillRectangle($body, 24, 62, 59, 20)
        foreach ($x in @(28, 41, 54, 67)) {
            $g.FillRectangle($body, $x, 57, 5, 6)
        }
        foreach ($x in @(35, 63)) {
            for ($i = 0; $i -lt 5; $i++) {
                $g.FillRectangle($ink, ($x + $i), (72 + $i), 2, 2)
                $g.FillRectangle($ink, ($x + $i), (76 - $i), 2, 2)
            }
        }
        $smokeY = 24 - [int][Math]::Floor(($phase % 0.8) * 17)
        $g.FillRectangle($foam, 48, $smokeY, 5, 5)
        $g.FillRectangle($foam, 52, ($smokeY - 3), 5, 5)
        return
    }

    $top = 47 - $bob
    $g.FillRectangle($body, 29, $top, 44, 32)
    $g.FillRectangle($body, 19, ($top + 10), 64, 11)
    $legs = @(29, 40, 56, 67)
    for ($index = 0; $index -lt $legs.Count; $index++) {
        $height = if (($script:state -eq 'Walk' -or $script:state -eq 'Run') -and
            (($stride + $index) % 2 -eq 0)) { 6 } else { 11 }
        $g.FillRectangle($body, $legs[$index], ($top + 32), 6, $height)
    }
    if ($script:state -eq 'Think') {
        $g.FillRectangle($ink, 36, ($top + 9), 9, 3)
        $g.FillRectangle($ink, 61, ($top + 7), 9, 3)
        $g.FillRectangle($blue, 42, 12, 34, 21)
        $g.FillRectangle($blue, 46, 8, 26, 29)
        $g.FillRectangle($blue, 51, 34, 12, 8)
        $g.FillRectangle($blue, 51, 40, 6, 4)
        $dots = 1 + ([int][Math]::Floor($phase * 3) % 3)
        for ($i = 0; $i -lt $dots; $i++) {
            $g.FillRectangle($ink, (49 + 7 * $i), 20, 4, 4)
        }
        return
    }

    if ($script:state -eq 'Bubble') {
        foreach ($x in @(35, 60)) {
            $g.FillRectangle($ink, ($x + 3), 53, 7, 3)
            $g.FillRectangle($ink, $x, 56, 3, 3)
            $g.FillRectangle($ink, ($x + 10), 56, 3, 3)
        }
        $g.FillRectangle($ink, 76, 62, 4, 4)
        $size = 6 + [int][Math]::Floor([Math]::Min(1.0, $phase / 1.4) * 16)
        $y = 58 - [int][Math]::Floor($phase * 14)
        if ($phase -lt 2.6) {
            $g.DrawEllipse([Drawing.Pens]::LightCyan, 77, $y, $size, $size)
            $g.FillRectangle($foam, 81, ($y + 3), 3, 3)
        } else {
            $g.FillRectangle($foam, 79, $y, 3, 3)
            $g.FillRectangle($foam, 92, ($y + 8), 3, 3)
        }
        return
    }

    $eye = if ([int][Math]::Floor($phase * 10) % 25 -eq 18) { 2 } else { 6 }
    $g.FillRectangle([Drawing.Brushes]::Black, (35 + $facing), ($top + 5), 6, $eye)
    $g.FillRectangle([Drawing.Brushes]::Black, (61 + $facing), ($top + 5), 6, $eye)
    if ($script:state -eq 'Run' -or $script:state -eq 'Spin') {
        $tail = if ($facing -gt 0) { 6 } else { 86 }
        $g.FillRectangle($spark, $tail, ($top + 19), 8, 2)
        $g.FillRectangle($spark, ($tail + 3), ($top + 25), 4, 2)
    }
})

$area = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$script:x = $area.Left + 10.0
$form.Location = [Drawing.Point]::new([int]$script:x, ($area.Bottom - $form.Height))
Set-Animation 'Walk'
$timer = [Windows.Forms.Timer]::new()
$timer.Interval = 32
$timer.Add_Tick({
    $delta = [Math]::Min(0.10, $clock.Elapsed.TotalSeconds)
    $clock.Restart()
    if (!$script:paused -and !$menu.Visible) {
        $script:elapsed += $delta
        if ($script:elapsed -ge $script:duration) {
            if ($script:state -eq 'Walk') {
                $actions = @('Hop', 'Run', 'Spin', 'Think', 'Bubble', 'Error', 'Code', 'Code')
                Set-Animation $actions[$random.Next($actions.Count)]
            } else {
                Set-Animation 'Walk'
            }
        }
        $speed = switch ($script:state) {
            'Walk' { 65 }; 'Run' { 235 }; 'Hop' { 95 }; default { 0 }
        }
        $script:x += $speed * $delta * $script:direction
    }
    $area = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $right = [Math]::Max($area.Left, $area.Right - $form.Width)
    $script:x = [Math]::Max($area.Left, [Math]::Min($script:x, $right))
    if ($script:x -ge $right) { $script:direction = -1 }
    elseif ($script:x -le $area.Left) { $script:direction = 1 }
    $location = [Drawing.Point]::new([int]$script:x, ($area.Bottom - $form.Height))
    if ($form.Location -ne $location) { $form.Location = $location }
    if (!$script:paused -and !$menu.Visible) { $form.Invalidate() }
})

$mutex = [Threading.Mutex]::new($false, 'Local\ClawdMascotaDeEscritorio')
$acquired = $false
try {
    try { $acquired = $mutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] { $acquired = $true }
    if (!$acquired) { return }
    $clock.Restart()
    $timer.Start()
    [Windows.Forms.Application]::Run($form)
}
finally {
    $timer.Dispose()
    $menu.Dispose()
    $form.Dispose()
    $errorFont.Dispose()
    foreach ($brush in @($body, $shell, $spark, $blue, $red, $foam)) {
        $brush.Dispose()
    }
    if ($acquired) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
