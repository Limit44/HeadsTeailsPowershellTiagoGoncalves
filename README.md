# HeadsTailsPS1MarottaGoncalves

PROD = FINAL PRODUCT
-
QUAL = TESTING, IF CHANGED, MAKE A COPY FIRST.
-- 
## COIN FLIP GAME – README

Dieses Spiel ist ein einfaches Coin-Flip-Spiel, das in PowerShell läuft.
Es basiert auf Zufall, Serien (Streaks) und einem einfachen Fortschrittssystem.

-----------------------------------------------------------------

VORAUSSETZUNGEN

- Windows
- PowerShell 5.1 oder höher

-----------------------------------------------------------------

Spiel starten

1. PowerShell öffnen.
2. Wechseln Sie in den Ordner mit der Datei:
   cd „Pfad\zur\Datei”
3. Falls nötig, die Skriptausführung erlauben: „Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass”.
4. Spiel starten: ./CoinFlip.ps1

-----------------------------------------------------------------

SPIELPRINZIP

- In jeder Runde wird eine Münze geworfen.
- Kopf ist seltener als Zahl.
- „Kopf” erhöht die „Kopf”-Serie.
- „Zahl” setzt die Kopf-Serie zurück und erhöht die Zahl-Serie.

-----------------------------------------------------------------
		
ZIEL:
Erreiche zehn Köpfe in Folge, um zu gewinnen!

-----------------------------------------------------------------

COMMANDS INGAME:



| Command:   | Beschreibung|
|:-----------|:----------------:|
|Flip x|Lässt den Coin mit einer der Vorgegebenen Mengen an Flips flipen|
|Shop|öffnet den Shop|
| Save|lässt dich das Game in deinem gewünschten Path abspeichern|
| Load |Lässt deinen Spielstand laden (muss bei wiederausführung des Scripts ausgeführt werden falls ein Spielstand vorhanden ist)|
|Stats|Zeigt dir deine Erfolge und Startistiken an |


COMMANDS SHOP

| Command:   | Beschreibung|
|:-----------|:----------------:|
|X|Exit Shop|
|1|Lucky Coin: Um den Coin upzugraden in diesen Schritten first +5%, then +15% x4, up to 100%|
|2|Jackpot Booster: Erhöt den "Base-Gewinn" immer x2|
|3|Lucky Charm: Garantiert, dass dein nächster Flip Heads ist|


-----------------------------------------------------------------

GELD
- Jeder Kopf bringt Geld.
- Das Gesamtgeld wird während der Session gezählt.

-----------------------------------------------------------------

SERIEN

Kopf-Serie
- Steigt mit jedem Kopf.
- Wird bei Zahl zurückgesetzt.

Zahl-Serie
- Steigt mit jeder Zahl.

-----------------------------------------------------------------

ERFOLGE
- Erfolge werden automatisch freigeschaltet.
- Sie basieren auf Serien und Geld.
- Sie gelten nur für die aktuelle Sitzung.

-----------------------------------------------------------------

Steuerung:
- Menügeführt
- Eingaben erfolgen über Zahlen oder Auswahloptionen.

-----------------------------------------------------------------

RESET
- Spiel schliessen = kompletter Reset
- Der Neustart beginnt von vorne.

-----------------------------------------------------------------
