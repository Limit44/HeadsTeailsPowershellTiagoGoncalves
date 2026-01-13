# Coin Flip Game in PowerShell
# 20% chance for Heads, 80% for Tails
# 10 consecutive Heads = Win

Clear-Host

# Initialize counters
$streak = 0
$targetStreak = 10
$random = New-Object System.Random
$money = 0
$dollarsPerHead = 1
$headChance = 0.3
$maxHeadChance = 1.0
$tailStreak = 0
$tailStreakLossThreshold = 12
$lives = 3
$luckyCharms = 0
$nextFlipGuaranteedHead = $false
$charmCost = 25
$headUpgradePrices = @(10, 50, 100, 500, 2000)
$headUpgradeGains = @(0.05, 0.15, 0.15, 0.15, 0.15)
$headUpgradeLevel = 0
$payoutUpgradePrices = @(10, 50, 100, 500, 2000)
$payoutUpgradeLevel = 0
$totalFlips = 0
$totalHeads = 0
$totalTails = 0
$longestHeadStreak = 0
$longestTailStreak = 0
$totalDollarsEarned = 0
$achievements = @(
    [pscustomobject]@{ Id = "A1"; Name = "Recovered from 12-tail streak"; Achieved = $false },
    [pscustomobject]@{ Id = "A2"; Name = "Win with base odds"; Achieved = $false },
    [pscustomobject]@{ Id = "A3"; Name = "Bank $500"; Achieved = $false },
    [pscustomobject]@{ Id = "A4"; Name = "Buy 3 Lucky Charms"; Achieved = $false },
    [pscustomobject]@{ Id = "A5"; Name = "Hit 15 heads in a session"; Achieved = $false }
)

$upgrades = @(
    [pscustomobject]@{
        Id = "1"
        Name = "Lucky Coin (first +5%, then +15% x4, up to 100%)"
        Cost = {
            if ($script:headUpgradeLevel -ge $script:headUpgradePrices.Count) {
                return $null
            }
            return $script:headUpgradePrices[$script:headUpgradeLevel]
        }
        Apply = {
            if ($script:headUpgradeLevel -ge $script:headUpgradePrices.Count) {
                Write-Host "Lucky Coin is fully upgraded." -ForegroundColor Yellow
                return $false
            }

            $plannedGain = $script:headUpgradeGains[$script:headUpgradeLevel]
            $actualGain = [Math]::Min($plannedGain, $script:maxHeadChance - $script:headChance)

            if ($actualGain -le 0) {
                Write-Host "Your coin already hits Heads every time. No further upgrade possible." -ForegroundColor Yellow
                return $false
            }

            $script:headChance += $actualGain
            $script:headUpgradeLevel++

            if ($script:headUpgradeLevel -ge $script:headUpgradePrices.Count -or $script:headChance -ge $script:maxHeadChance) {
                $script:headChance = $script:maxHeadChance
                $script:headUpgradeLevel = $script:headUpgradePrices.Count
            }

            Write-Host ("Heads chance boosted to {0}%." -f ([Math]::Round($script:headChance * 100, 1))) -ForegroundColor Green
            return $true
        }
    }
    [pscustomobject]@{
        Id = "2"
        Name = "Jackpot Booster (double dollars per Head)"
        Cost = {
            if ($script:payoutUpgradeLevel -ge $script:payoutUpgradePrices.Count) {
                return $null
            }
            return $script:payoutUpgradePrices[$script:payoutUpgradeLevel]
        }
        Apply = {
            if ($script:payoutUpgradeLevel -ge $script:payoutUpgradePrices.Count) {
                Write-Host "Jackpot Booster is fully upgraded." -ForegroundColor Yellow
                return $false
            }

            $script:dollarsPerHead *= 2
            $script:payoutUpgradeLevel++
            Write-Host ("Each Head now pays $" + $script:dollarsPerHead + ".") -ForegroundColor Green
            return $true
        }
    }
    [pscustomobject]@{
        Id = "3"
        Name = "Lucky Charm (guarantees next flip = Heads)"
        Cost = {
            return $script:charmCost
        }
        Apply = {
            # Shop performs the actual deduction; this guard prevents direct use when short on funds.
            if ($script:money -lt $script:charmCost) {
                Write-Host ("Not enough dollars. Need ${0} more to buy a Lucky Charm." -f ($script:charmCost - $script:money)) -ForegroundColor Yellow
                return $false
            }
            $script:luckyCharms++
            Write-Host ("Bought a Lucky Charm. You now have {0}. Use 'Charm' to force your next flip to Heads." -f $script:luckyCharms) -ForegroundColor Green
            if ($script:luckyCharms -ge 3) {
                ($script:achievements | Where-Object { $_.Id -eq "A4" }).Achieved = $true
            }
            return $true
        }
    }
)

function Show-Menu {
    Write-Host ""
    Write-Host "=== COIN FLIP GAME ==="
    Write-Host "You have a 20% chance of getting Heads each flip."
    Write-Host "Get 10 Heads in a row to win!"
    Write-Host ("Lives remaining: {0}" -f $script:lives) -ForegroundColor DarkCyan
    Write-Host ("Tail streak toward losing a life: {0}/{1}" -f $script:tailStreak, $script:tailStreakLossThreshold) -ForegroundColor DarkYellow
    Write-Host ("You currently have $money dollars total." -f $script:money) -ForegroundColor Cyan
    Write-Host ("Lucky Charms: {0} (use with 'Charm' to force next flip = Heads; buy in Shop)." -f $script:luckyCharms) -ForegroundColor Magenta
    Write-Host ""
    Write-Host "Commands:"
    Write-Host "  Flip 20x   - flip 20 times"
    Write-Host "  Flip 50x   - flip 50 times"
    Write-Host "  Flip 75x   - flip 75 times"
    Write-Host "  Flip 100x  - flip 100 times"
    Write-Host "  Flip 200x  - flip 200 times"
    Write-Host ("  Charm      - spend a Lucky Charm to force your next flip to Heads (Cost to buy in Shop: $charmCost)" -f $script:charmCost)
    Write-Host "  Stats      - view session stats and achievements"
    Write-Host "  Shop      - open the upgrade shop"
    Write-Host "  Save      - save your current session"
    Write-Host "  Load      - load a saved session"
    Write-Host ""
    Write-Host "Use your dollars in the Shop to buy upgrades and tilt the odds in your favor!"
    Write-Host ""
}

Show-Menu

function Show-LossJoke {
    try {
        $joke = Invoke-RestMethod -Uri "https://v2.jokeapi.dev/joke/Any?type=single"
        if ($joke -and $joke.joke) {
            Write-Host ""
            Write-Host "You lost, but here's a joke to cheer you up:" -ForegroundColor Cyan
            Write-Host $joke.joke -ForegroundColor DarkGray
        }
    }
    catch {
        Write-Host ""
        Write-Host "You lost... and I couldn't fetch a joke this time." -ForegroundColor DarkGray
    }
}

function Get-DefaultSavePath {
    return (Join-Path -Path (Get-Location) -ChildPath "coinflip-save.json")
}

function Save-Game {
    param(
        [string]$Path
    )

    if (-not $Path) {
        $Path = Get-DefaultSavePath
    }

    try {
        $state = [pscustomobject]@{
            Money                   = $script:money
            DollarsPerHead          = $script:dollarsPerHead
            HeadChance              = $script:headChance
            MaxHeadChance           = $script:maxHeadChance
            TailStreak              = $script:tailStreak
            TailStreakLossThreshold = $script:tailStreakLossThreshold
            Lives                   = $script:lives
            LuckyCharms             = $script:luckyCharms
            NextFlipGuaranteedHead  = $script:nextFlipGuaranteedHead
            HeadUpgradeLevel        = $script:headUpgradeLevel
            PayoutUpgradeLevel      = $script:payoutUpgradeLevel
            TotalFlips              = $script:totalFlips
            TotalHeads              = $script:totalHeads
            TotalTails              = $script:totalTails
            LongestHeadStreak       = $script:longestHeadStreak
            LongestTailStreak       = $script:longestTailStreak
            TotalDollarsEarned      = $script:totalDollarsEarned
            Streak                  = $script:streak
            TargetStreak            = $script:targetStreak
            Achievements            = $script:achievements
        }

        $state | ConvertTo-Json -Depth 6 | Set-Content -Path $Path -Encoding UTF8
        Write-Host ("Game saved to {0}" -f $Path) -ForegroundColor Green
    }
    catch {
        Write-Host ("Failed to save game: {0}" -f $_.Exception.Message) -ForegroundColor Red
    }
}

function Load-Game {
    param(
        [string]$Path
    )

    if (-not $Path) {
        $Path = Get-DefaultSavePath
    }

    if (-not (Test-Path -Path $Path)) {
        Write-Host ("Save file not found at {0}" -f $Path) -ForegroundColor Yellow
        return
    }

    try {
        $data = Get-Content -Raw -Path $Path | ConvertFrom-Json
        if (-not $data) {
            Write-Host "Save file was empty or invalid." -ForegroundColor Yellow
            return
        }

        $script:money = [int]$data.Money
        $script:dollarsPerHead = [int]$data.DollarsPerHead
        $script:headChance = [double]$data.HeadChance
        $script:maxHeadChance = [double]$data.MaxHeadChance
        $script:tailStreak = [int]$data.TailStreak
        $script:tailStreakLossThreshold = [int]$data.TailStreakLossThreshold
        $script:lives = [int]$data.Lives
        $script:luckyCharms = [int]$data.LuckyCharms
        $script:nextFlipGuaranteedHead = [bool]$data.NextFlipGuaranteedHead
        $script:headUpgradeLevel = [int]$data.HeadUpgradeLevel
        $script:payoutUpgradeLevel = [int]$data.PayoutUpgradeLevel
        $script:totalFlips = [int]$data.TotalFlips
        $script:totalHeads = [int]$data.TotalHeads
        $script:totalTails = [int]$data.TotalTails
        $script:longestHeadStreak = [int]$data.LongestHeadStreak
        $script:longestTailStreak = [int]$data.LongestTailStreak
        $script:totalDollarsEarned = [int]$data.TotalDollarsEarned
        $script:streak = [int]$data.Streak
        $script:targetStreak = [int]$data.TargetStreak

        $script:achievements = @()
        foreach ($a in $data.Achievements) {
            $script:achievements += [pscustomobject]@{
                Id       = $a.Id
                Name     = $a.Name
                Achieved = [bool]$a.Achieved
            }
        }

        Write-Host ("Game loaded from {0}" -f $Path) -ForegroundColor Green
    }
    catch {
        Write-Host ("Failed to load game: {0}" -f $_.Exception.Message) -ForegroundColor Red
    }
}

function Show-StatsAndAchievements {
    param(
        [string]$Title = "=== STATS ===",
        [switch]$IncludeBalance
    )

    Write-Host ""
    Write-Host $Title -ForegroundColor Cyan
    Write-Host ("Total flips: {0} (Heads: {1}, Tails: {2})" -f $script:totalFlips, $script:totalHeads, $script:totalTails)
    Write-Host ("Longest head streak: {0}" -f $script:longestHeadStreak)
    Write-Host ("Longest tail streak: {0}" -f $script:longestTailStreak)
    Write-Host ("Total dollars earned (not counting spends): ${0}" -f $script:totalDollarsEarned)
    Write-Host ("Lucky Charms owned: {0}" -f $script:luckyCharms)
    if ($IncludeBalance) {
        Write-Host ("Final balance: ${0}" -f $script:money) -ForegroundColor Cyan
    }
    Write-Host ""
    Write-Host "=== ACHIEVEMENTS ===" -ForegroundColor Cyan
    foreach ($a in $script:achievements) {
        $status = if ($a.Achieved) { "[Unlocked]" } else { "[Locked]" }
        $color = if ($a.Achieved) { "Green" } else { "DarkGray" }
        Write-Host ("{0} {1}" -f $status, $a.Name) -ForegroundColor $color
    }
}

function Open-Shop {
    param(
        [ref]$money
    )

    while ($true) {
        Write-Host ""
        Write-Host "=== SHOP ===" -ForegroundColor Magenta
        Write-Host ("Dollars available: $" + $money.Value) -ForegroundColor Cyan

        foreach ($upgrade in $script:upgrades) {
            $costValue = if ($upgrade.Cost -is [scriptblock]) { & $upgrade.Cost } else { $upgrade.Cost }

            if ($costValue -eq $null) {
                Write-Host ("  {0}. {1} - MAXED" -f $upgrade.Id, $upgrade.Name) -ForegroundColor DarkGray
                continue
            }

            switch ($upgrade.Id) {
                "1" {
                    if ($script:headUpgradeLevel -lt $script:headUpgradePrices.Count) {
                        $futurePrices = $script:headUpgradePrices[$script:headUpgradeLevel..($script:headUpgradePrices.Count - 1)]
                    }
                    else {
                        $futurePrices = @()
                    }
                }
                "2" {
                    $futurePrices = $script:payoutUpgradePrices[$script:payoutUpgradeLevel..($script:payoutUpgradePrices.Count - 1)]
                }
                default {
                    $futurePrices = @()
                }
            }

            if ($futurePrices.Count -gt 0) {
                $futureString = ($futurePrices -join ", ")
                Write-Host ('  {0}. {1} - Current Price: ${2} (Upcoming costs: {3})' -f $upgrade.Id, $upgrade.Name, $costValue, $futureString)
            }
            else {
                Write-Host ('  {0}. {1} - Price: ${2}' -f $upgrade.Id, $upgrade.Name, $costValue)
            }
        }

        Write-Host "  X. Exit shop"
        $choice = Read-Host "Choose an upgrade to buy"

        if (-not $choice) {
            continue
        }

        if ($choice.ToLower() -eq "x") {
            Write-Host "Leaving the shop." -ForegroundColor Magenta
            break
        }

        $selected = $script:upgrades | Where-Object { $_.Id -eq $choice }

        if (-not $selected) {
            Write-Host "That option is not available." -ForegroundColor Yellow
            continue
        }

        $selectedCost = if ($selected.Cost -is [scriptblock]) { & $selected.Cost } else { $selected.Cost }

        if ($selectedCost -eq $null) {
            Write-Host "That upgrade is already maxed out." -ForegroundColor Yellow
            continue
        }

        if ($money.Value -lt $selectedCost) {
            Write-Host ("Not enough dollars. You need $" + ($selectedCost - $money.Value) + " more.") -ForegroundColor Yellow
            continue
        }

        $purchaseSucceeded = & $selected.Apply

        if ($purchaseSucceeded) {
            $money.Value -= $selectedCost
            Write-Host ("Purchase successful! Remaining balance: $" + $money.Value + ".") -ForegroundColor Green
        }
        else {
            Write-Host "No dollars spent on that attempt." -ForegroundColor DarkGray
        }
    }
}

while ($true) {
    $input = Read-Host "Enter command"

    if ($input.ToLower() -eq "shop") {
        Open-Shop ([ref]$money)
        Show-Menu
        continue
    }
    elseif ($input.ToLower() -eq "save") {
        $path = Read-Host ("Enter save file path (blank = {0})" -f (Get-DefaultSavePath))
        Save-Game -Path $path
        Show-Menu
        continue
    }
    elseif ($input.ToLower() -eq "load") {
        $path = Read-Host ("Enter save file path to load (blank = {0})" -f (Get-DefaultSavePath))
        Load-Game -Path $path
        Show-Menu
        continue
    }
    elseif ($input.ToLower() -eq "stats") {
        Show-StatsAndAchievements
        Show-Menu
        continue
    }
    elseif ($input.ToLower() -eq "charm") {
        if ($luckyCharms -le 0) {
            Write-Host "No Lucky Charms available to use." -ForegroundColor Yellow
        }
        else {
            $luckyCharms--
            $nextFlipGuaranteedHead = $true
            Write-Host ("Lucky Charm primed! Next flip will be Heads. Charms left: {0}" -f $luckyCharms) -ForegroundColor Green
        }
        Show-Menu
        continue
    }

    switch ($input.ToLower()) {
        "flip 20x" { $times = 20 }
        "flip 50x" { $times = 50 }
        "flip 75x" { $times = 75 }
        "flip 100x" { $times = 100 }
        "flip 200x" { $times = 200 }
        default {
            Show-Menu
            continue
        }
    }

    for ($i = 0; $i -lt $times; $i++) {
        $totalFlips++
        $chance = $random.NextDouble()

        if ($nextFlipGuaranteedHead) {
            $nextFlipGuaranteedHead = $false
            $chance = 0
        }

        if ($chance -lt $headChance) {
            $result = "Heads"
            $streak++
            $money += $dollarsPerHead
            $totalDollarsEarned += $dollarsPerHead
            $totalHeads++
            $tailStreak = 0
            Write-Host ("Flip: {0} (Head streak: {1}/{2})" -f $result, $streak, $targetStreak) -ForegroundColor Green
        }
        else {
            $result = "Tails"
            $streak = 0
            $tailStreak++
            $totalTails++
            Write-Host ("Flip: {0} (Tail streak: {1}/{2})" -f $result, $tailStreak, $tailStreakLossThreshold) -ForegroundColor Red

            if ($tailStreak -ge $tailStreakLossThreshold) {
                $lives--
                Show-LossJoke
                $tailStreak = 0
                if ($lives -gt 0) {
                    Write-Host ("You lost a life! Lives remaining: {0}" -f $lives) -ForegroundColor DarkYellow
                }
                else {
                    Write-Host "You lost your last life. Game over!" -ForegroundColor Red
                    Show-StatsAndAchievements -Title "=== FINAL STATS ===" -IncludeBalance
                    return
                }
            }
        }

        # Delay between flips so results are readable
        Start-Sleep -Seconds 0.5

        if ($streak -ge $targetStreak) {
            Write-Host ""
            $wonAtBaseOdds = ($headChance -eq 0.2 -and $dollarsPerHead -eq 2)
            Write-Host ("Congratulations! You hit 10x Heads in a row! You win!") -ForegroundColor Yellow
            if ($wonAtBaseOdds) {
                ($achievements | Where-Object { $_.Id -eq "A2" }).Achieved = $true
            }
            Show-StatsAndAchievements -Title "=== FINAL STATS ===" -IncludeBalance
            return
        }

        $longestHeadStreak = [Math]::Max($longestHeadStreak, $streak)
        $longestTailStreak = [Math]::Max($longestTailStreak, $tailStreak)
        if ($tailStreak -eq 12) {
            ($achievements | Where-Object { $_.Id -eq "A1" }).Achieved = $true
        }
        if ($streak -ge 15) {
            ($achievements | Where-Object { $_.Id -eq "A5" }).Achieved = $true
        }
        if ($money -ge 500) {
            ($achievements | Where-Object { $_.Id -eq "A3" }).Achieved = $true
        }
    }
    Show-Menu
}
