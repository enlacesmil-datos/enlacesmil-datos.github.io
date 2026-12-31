# Copia del euríbor y de los tipos del BCE. Lo lanza guia.yml. Uso: guia-bce.ps1 -Web carpeta
param([Parameter(Mandatory = $true)][string]$Web)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$series = @(
    @('bce-euribor.csv', 'M.U2.EUR.RT.MM.EURIBOR1YD_.HSTA', 2),
    @('bce-deposito.csv', 'D.U2.EUR.4F.KR.DFR.LEV', 1),
    @('bce-principal.csv', 'D.U2.EUR.4F.KR.MRR_FR.LEV', 1)
)
foreach ($x in $series) {
    $destino = Join-Path $Web "eneldiadehoy\$($x[0])"; $fallo = ''; $texto = $null
    foreach ($vez in 1..2) {
        try {
            $r = [Net.HttpWebRequest]::Create("https://data-api.ecb.europa.eu/service/data/FM/$($x[1])?lastNObservations=$($x[2])&format=csvdata"); $r.Timeout = 60000; $r.ReadWriteTimeout = 60000; $r.UserAgent = 'Mozilla/5.0'
            $p = $r.GetResponse(); try { $t = (New-Object IO.StreamReader($p.GetResponseStream(), [Text.Encoding]::UTF8)).ReadToEnd() } finally { $p.Close() }
            $filas = @($t | ConvertFrom-Csv); $v = 0.0
            if ($filas.Count -ne $x[2]) { throw "vienen $($filas.Count) datos" }
            foreach ($f in $filas) { if ($f.TIME_PERIOD -notmatch '^\d{4}-\d{2}' -or -not [double]::TryParse($f.OBS_VALUE, 'Float', [Globalization.CultureInfo]::InvariantCulture, [ref]$v) -or [Math]::Abs($v) -gt 25) { throw "dato raro: $($f.TIME_PERIOD) $($f.OBS_VALUE)" } }
            $texto = $t; break
        } catch { $fallo = $_.Exception.Message }
    }
    if (-not $texto) { Write-Output "Aviso BCE, $($x[0]): se queda la copia anterior ($fallo)"; continue }
    if ((Test-Path $destino) -and [IO.File]::ReadAllText($destino) -ceq $texto) { continue }
    [IO.File]::WriteAllText($destino, $texto, (New-Object Text.UTF8Encoding $false)); Write-Output "BCE, $($x[0]): $($filas[-1].TIME_PERIOD) = $($filas[-1].OBS_VALUE) %"
}
