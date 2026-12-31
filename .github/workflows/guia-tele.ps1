# Programación de TV (tele.json) a partir de Open-EPG. Lo lanza guia.yml. Uso: guia-tele.ps1 -Web carpeta -SoloTele
param([Parameter(Mandatory = $true)][string]$Web, [switch]$SoloCine, [switch]$SoloTele)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$destino = Join-Path $Web 'eneldiadehoy'
$sinBom = New-Object Text.UTF8Encoding $false
function Baja([string]$u, [int]$s = 60, [hashtable]$h = @{}) {
    $c = @{ 'User-Agent' = 'enlacesmil-datos/1.0' } + $h
    $r = Invoke-WebRequest -UseBasicParsing -Uri $u -TimeoutSec $s -Headers $c
    [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
}
function Guarda([string]$nombre, $obj) {
    $f = Join-Path $destino $nombre
    [IO.File]::WriteAllText($f, (ConvertTo-Json -InputObject $obj -Depth 6 -Compress), $sinBom)
    '{0}: {1:N0} KB' -f $nombre, ((Get-Item $f).Length / 1KB)
}
function LeeViejo([string]$nombre) {
    $f = Join-Path $destino $nombre
    if (Test-Path $f) { try { return [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8) | ConvertFrom-Json } catch {} }
    $null
}
$generado = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')

if (-not $SoloCine) {
$canales = @(
    @('La1.TV','La 1'), @('La2.TV','La 2'), @('Antena 3.es','Antena 3'), @('Cuatro.TV','Cuatro'), @('Telecinco.TV','Telecinco'), @('laSexta.es','laSexta'),
    @('LaSeptima.TV','La Séptima'), @('24Horas.TV','24 Horas'), @('TDP.TV','Teledeporte'), @('Clan.TV','Clan'), @('Neox.es','Neox'), @('Nova.es','Nova'), @('Mega.es','Mega'),
    @('Atreseries.es','Atreseries'), @('FDF.TV','FDF'), @('Energy.TV','Energy'), @('Divinity.TV','Divinity'), @('Bemad.TV','BeMad'), @('Boing.TV','Boing'), @('DMax.TV','DMAX'),
    @('13.TV','Trece'), @('ElToroTV.TV','El Toro TV'), @('GOL.TV','Replay'),
    @('CanalSurA.TV','Canal Sur'), @('AragonTV.TV','Aragón TV'), @('TPA.TV','TPA'), @('IB3.TV','IB3'), @('Canarias.TV','Televisión Canaria'), @('CMM.TV','CMM'), @('La7.TV','La 7 CyL'),
    @('TV3.TV','TV3'), @('APUNT.TV','À Punt'), @('Extremadura.TV','Canal Extremadura'), @('TVGAL.TV','TVG'), @('Telemadrid.TV','Telemadrid'), @('7RM.TV','La 7 Murcia'),
    @('NaTV.TV','Navarra TV'), @('ETB2.TV','ETB 2'), @('7Rioja.TV','7 La Rioja'))
$quiero = @{}; foreach ($c in $canales) { $quiero[$c[0]] = $c[1] }
$webs = @{
    'LaSeptima.TV' = 'https://laseptima.com/la-septima-tv-directo/'; 'Atreseries.es' = 'https://www.atresplayer.com/directos/atreseries/'; 'DMax.TV' = 'https://dmax.marca.com/en-directo'
    'DKISS.TV' = 'https://www.dkiss.es'; 'TEN.TV' = 'https://tentv.es'; 'ElToroTV.TV' = 'https://eltorotv.com/tv-en-directo'; 'GOL.TV' = 'https://replaytv.es/'
    'RMTV.TV' = 'https://www.realmadrid.com/real-madrid-tv'; 'La7.TV' = 'https://www.cyltvplay.es/player/d3badef6-d229-4a27-9609-03df3d17ca3/la7/la7'
    '7RM.TV' = 'https://www.la7tv.es/video/a-la-carta/7tv-en-directo/20220810150726000939.html'; 'NaTV.TV' = 'https://www.navarratelevision.es/Directo'; '7Rioja.TV' = 'https://www.7rioja.tv/Directo'
}
$logo = 'https://enlacesmil-datos.github.io/logo-tv-{0}.png'
$logos = @{
    'La1.TV' = $logo -f 'la1'; 'La2.TV' = $logo -f 'la2'; 'Antena 3.es' = $logo -f 'antena3'; 'Cuatro.TV' = $logo -f 'cuatro'; 'Telecinco.TV' = $logo -f 'telecinco'
    'laSexta.es' = $logo -f 'lasexta'; 'LaSeptima.TV' = $logo -f 'septima'; '24Horas.TV' = $logo -f '24h'; 'TDP.TV' = $logo -f 'tdp'; 'Clan.TV' = $logo -f 'clan'; 'Neox.es' = $logo -f 'neox'; 'Nova.es' = $logo -f 'nova'
    'Mega.es' = $logo -f 'mega'; 'Atreseries.es' = $logo -f 'atreseries'; 'FDF.TV' = $logo -f 'fdf'; 'Energy.TV' = $logo -f 'energy'; 'Divinity.TV' = $logo -f 'divinity'; 'Bemad.TV' = $logo -f 'bemad'
    'Boing.TV' = $logo -f 'boing'; 'DMax.TV' = $logo -f 'dmax'; 'DKISS.TV' = $logo -f 'dkiss'; 'TEN.TV' = $logo -f 'ten'; '13.TV' = $logo -f 'trece'; 'ElToroTV.TV' = $logo -f 'eltoro'
    'GOL.TV' = $logo -f 'replay'; 'RMTV.TV' = $logo -f 'rmtv'
    'CanalSurA.TV' = $logo -f 'canalsur'; 'AragonTV.TV' = $logo -f 'aragontv'; 'TPA.TV' = $logo -f 'tpa'; 'IB3.TV' = $logo -f 'ib3'; 'Canarias.TV' = $logo -f 'canarias'; 'CMM.TV' = $logo -f 'cmm'
    'La7.TV' = $logo -f 'cyl'; 'TV3.TV' = $logo -f 'tv3'; 'APUNT.TV' = $logo -f 'apunt'; 'Extremadura.TV' = $logo -f 'extremadura'; 'TVGAL.TV' = $logo -f 'tvg'; 'Telemadrid.TV' = $logo -f 'telemadrid'
    '7RM.TV' = $logo -f 'la7murcia'; 'NaTV.TV' = $logo -f 'navarra'; 'ETB2.TV' = $logo -f 'etb'; '7Rioja.TV' = $logo -f 'rioja'
}
$ahora = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$desde = $ahora - 12 * 3600; $hasta = $ahora + 60 * 3600
$prog = @{}
function Mete([string]$id, [long]$a, [long]$b, [string]$t, [string]$img) {
    if ($b -le $a -or $b -lt $desde -or $a -gt $hasta -or -not $t.Trim()) { return }
    if (-not $prog.ContainsKey($id)) { $prog[$id] = New-Object Collections.ArrayList }
    $t = ($t -replace '<[^>]*>', '' -replace '^\s*a href=\S*?-\d+(?=\p{Lu}|¡|¿|\d)', '' -replace '^\s*a href=\S+\s*', '').Trim()
    if (-not $t) { return }
    $p = [ordered]@{ a = $a; b = $b; t = $t }
    if ($img) { $p.c = $img }
    [void]$prog[$id].Add($p)
}
$nombresEpg = @{
    'La1.TV' = 'LA 1.es','La 1.es'; 'La2.TV' = 'LA 2.es','La 2.es'; 'Antena 3.es' = ,'Antena 3.es'; 'Cuatro.TV' = ,'Cuatro.es'; 'Telecinco.TV' = ,'Telecinco.es'; 'laSexta.es' = 'La Sexta.es','laSexta.es'
    'LaSeptima.TV' = ,'La Séptima.es'; '24Horas.TV' = '24 Horas.es','Canal 24 h.es'; 'TDP.TV' = ,'Teledeporte.es'; 'Clan.TV' = 'Clan TVE.es','Clan.es'; 'Neox.es' = ,'Neox.es'; 'Nova.es' = ,'Nova.es'; 'Mega.es' = ,'Mega.es'
    'Atreseries.es' = ,'Atreseries.es'; 'FDF.TV' = 'Factoría de Ficción.es','FDF Telecinco.es'; 'Energy.TV' = ,'Energy.es'; 'Divinity.TV' = ,'Divinity.es'; 'Bemad.TV' = 'BE MAD.es','Be Mad.es'; 'Boing.TV' = ,'Boing.es'; 'DMax.TV' = ,'DMAX.es'
    'DKISS.TV' = 'DKISS.es','Dkiss.es'; 'TEN.TV' = ,'Ten.es'; '13.TV' = ,'13 TV.es'; 'ElToroTV.TV' = ,'El Toro TV.es'; 'GOL.TV' = ,'Gol TV.es'
    'CanalSurA.TV' = 'Canal Sur Andalucía.es','Canal Sur.es'; 'AragonTV.TV' = ,'Aragón TV.es'; 'TPA.TV' = ,'TPA.es'; 'IB3.TV' = ,'IB3.es'; 'Canarias.TV' = 'TV Canaria.es','TelevisiónCanaria.es'
    'CMM.TV' = 'Castilla la Mancha TV.es','Castilla - La Mancha TV.es'; 'La7.TV' = 'La 7.es','CyLTV.es'; 'TV3.TV' = 'TV3.es','TV3 Cat.es','TV3CAT.es'; 'APUNT.TV' = ,'À Punt.es'
    'Extremadura.TV' = 'Canal Extremadura.es','Canal Extremadura TV.es'; 'TVGAL.TV' = 'TVG -TV Galicia.es','TVG.es','Galicia TV.es'; 'Telemadrid.TV' = ,'Telemadrid.es'
    '7RM.TV' = '7 TV Región Murcia.es','7 Región de Murcia.es'; 'NaTV.TV' = 'Navarra TV.es','Navarra Televisión.es'; 'ETB2.TV' = 'etb2.es','ETB 2.es'
}
$nombresEpg['GOL.TV'] += 'GOL.es','Replay.es','Replay TV.es'; $nombresEpg['CMM.TV'] += 'CMMTV.es'; $nombresEpg['24Horas.TV'] += 'Canal24horas.es'; $nombresEpg['13.TV'] += 'TRECE.es'
function Norma([string]$s) { ([Text.RegularExpressions.Regex]::Replace($s.Normalize([Text.NormalizationForm]::FormD), '\p{Mn}', '')).ToLowerInvariant() -replace '[^a-z0-9.]', '' }
$canalDe = @{}; foreach ($id in $nombresEpg.Keys) { foreach ($n in $nombresEpg[$id]) { $canalDe[(Norma $n)] = $id } }
$copiaEpg = Join-Path (Split-Path $Web -Parent) 'cache-epg'
if (-not (Test-Path $copiaEpg)) { New-Item -ItemType Directory -Path $copiaEpg | Out-Null }
function GuiaDelDia([string]$nombre) {
    $f = Join-Path $copiaEpg "$nombre.xml"
    $corte = (Get-Date).Date
    $toca = $corte.ToString('yyyyMMdd')
    if ((Test-Path $f) -and (Get-Item $f).LastWriteTime -ge $corte) {
        $t = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)
        if ($t.Contains('<programme start="' + $toca)) { return $t }
        Write-Output "Open-EPG: la copia de $nombre no trae el $toca; se vuelve a pedir" | Out-Host
    }
    try {
        $r = Invoke-WebRequest -UseBasicParsing -Uri "https://www.open-epg.com/files/$nombre.xml" -TimeoutSec 180 -Headers @{ 'User-Agent' = 'enlacesmil-datos/1.0' }
        $t = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
        if ($t -match '<programme ') {
            [IO.File]::WriteAllText($f, $t, $sinBom)
            $lm = [string]$r.Headers['Last-Modified']; if (-not $lm) { $lm = (Get-Date).ToUniversalTime().ToString('r') }
            [IO.File]::WriteAllText("$f.fecha", $lm, $sinBom)
            return $t
        }
        Write-Output "Aviso Open-EPG: $nombre viene vacío" | Out-Host
    } catch { Write-Output "Aviso Open-EPG ($nombre): $($_.Exception.Message)" | Out-Host }
    if (Test-Path $f) { return [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8) }
    ''
}
$rx = '<programme start="(\d{14}) ([+-]\d{2})(\d{2})" stop="(\d{14}) ([+-]\d{2})(\d{2})" channel="([^"]+)">\s*<title[^>]*>([^<]*)</title>'
$inv = [Globalization.CultureInfo]::InvariantCulture
$leidas = @{}
foreach ($guia in @('spain')) {
    $leidas[$guia] = New-Object Collections.ArrayList
    try {
        $x = GuiaDelDia $guia
        foreach ($m in [regex]::Matches($x, $rx)) {
            $g = $m.Groups; $id = $canalDe[(Norma ([Net.WebUtility]::HtmlDecode($g[7].Value)))]
            if (-not $id) { continue }
            $a = [DateTimeOffset]::ParseExact("$($g[1].Value) $($g[2].Value):$($g[3].Value)", 'yyyyMMddHHmmss zzz', $inv).ToUnixTimeSeconds()
            $b = [DateTimeOffset]::ParseExact("$($g[4].Value) $($g[5].Value):$($g[6].Value)", 'yyyyMMddHHmmss zzz', $inv).ToUnixTimeSeconds()
            [void]$leidas[$guia].Add(@($id, $a, $b, [Net.WebUtility]::HtmlDecode($g[8].Value), (Norma ([Net.WebUtility]::HtmlDecode($g[7].Value)))))
        }
    } catch { Write-Output "Aviso Open-EPG ($guia): $($_.Exception.Message)" }
}
$fijos = @(
    @('La1.TV', '^telediario 1', 15.0), @('La1.TV', '^telediario 2', 21.0), @('Antena 3.es', '^antena 3 noticias 1', 15.0), @('Antena 3.es', '^antena 3 noticias 2', 21.0),
    @('Telecinco.TV', '^informativos telecinco$', 15.0), @('Telecinco.TV', '^informativos telecinco noche', 21.0), @('laSexta.es', '^lasexta noticias 1', 14.5), @('laSexta.es', '^lasexta noticias 2', 20.0),
    @('Cuatro.TV', '^noticias cuatro mediod', 14.0), @('Cuatro.TV', '^noticias cuatro noche', 20.0), @('TV3.TV', '^telenot.cies migdia', 14.5), @('TV3.TV', '^telenot.cies vespre', 21.0),
    @('CanalSurA.TV', '^canal sur noticias 1', 14.5), @('CanalSurA.TV', '^canal sur noticias 2', 20.5), @('AragonTV.TV', '^arag.n noticias 1', 14.0), @('ETB2.TV', '^teleberri 1', 15.0), @('ETB2.TV', '^teleberri 2', 21.0))
$zonaEs = [TimeZoneInfo]::FindSystemTimeZoneById('Romance Standard Time')
function DiaEs([long]$s) { [TimeZoneInfo]::ConvertTimeFromUtc([DateTimeOffset]::FromUnixTimeSeconds($s).UtcDateTime, $zonaEs) }
$votosDia = @{}; $votos = @{}
foreach ($p in $leidas['spain']) {
    foreach ($x in $fijos) {
        if ($x[0] -ne $p[0] -or $p[3].Trim() -notmatch ('(?i)' + $x[1])) { continue }
        $h = DiaEs $p[1]; $dif = $x[2] - $h.TimeOfDay.TotalHours; $horas = [int][math]::Round($dif)
        if ([math]::Abs($horas) -gt 2 -or [math]::Abs($dif - $horas) -gt .34) { continue }
        $d = $h.ToString('yyyyMMdd'); if (-not $votosDia[$d]) { $votosDia[$d] = @{} }
        $votosDia[$d][$horas] = 1 + [int]$votosDia[$d][$horas]; $votos[$horas] = 1 + [int]$votos[$horas]
    }
}
function Acuerdo($v) { if (-not $v) { return $null }; $n = ($v.Values | Measure-Object -Sum).Sum; $m = $v.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 1
    if ($m.Value -ge 5 -and $m.Value -ge .7 * $n) { [int]$m.Key } else { $null } }
$general = Acuerdo $votos; $dias = @{}
if ($null -eq $general -and $leidas['spain'].Count) { Write-Output 'Aviso Open-EPG: no se ha podido comprobar la hora con los informativos; se deja como viene' }
foreach ($p in $leidas['spain']) {
    $d = (DiaEs $p[1]).ToString('yyyyMMdd')
    if (-not $dias.ContainsKey($d)) { $x = Acuerdo $votosDia[$d]; $dias[$d] = if ($null -ne $x) { $x } elseif ($null -ne $general) { $general } else { 0 } }
    $p[1] += 3600 * $dias[$d]; $p[2] += 3600 * $dias[$d]
}
$conCambio = @($dias.Keys | Where-Object { $dias[$_] } | Sort-Object)
if ($conCambio.Count) { Write-Output ('Open-EPG: hora corregida con los informativos: ' + (($conCambio | ForEach-Object { '{0} {1:+0;-0} h' -f $_, $dias[$_] }) -join ', ')) }
$preferida = @{ '13.TV' = 'trece.es'; 'TVGAL.TV' = 'tvg.es' }
$cuantos = @{}
foreach ($p in $leidas['spain']) { if ($p[2] -gt $desde -and $p[1] -lt $hasta) { if (-not $cuantos[$p[0]]) { $cuantos[$p[0]] = @{} }; $cuantos[$p[0]][$p[4]] = 1 + [int]$cuantos[$p[0]][$p[4]] } }
$elegida = @{}
foreach ($id in $cuantos.Keys) {
    $pr = $preferida[$id]
    $elegida[$id] = if ($pr -and [int]$cuantos[$id][$pr] -ge 5) { $pr } else { ($cuantos[$id].GetEnumerator() | Where-Object { $_.Key -ne '13tv.es' } | Sort-Object @{ e = 'Value'; Descending = $true }, Key | Select-Object -First 1).Key }
}
$unicas = New-Object Collections.ArrayList
foreach ($p in $leidas['spain']) { if ($p[4] -ne '13tv.es' -and $elegida[$p[0]] -eq $p[4]) { [void]$unicas.Add($p) } }
$leidas['spain'] = $unicas
$tn = @($leidas['spain'] | Where-Object { $_[0] -eq 'Canarias.TV' -and $_[3].Trim() -match '(?i)^telenoticias 1' } | ForEach-Object { [int][math]::Round(15.5 - (DiaEs $_[1]).TimeOfDay.TotalHours) } | Where-Object { [math]::Abs($_) -le 2 } | Group-Object | Sort-Object Count -Descending)
if ($tn.Count -and [int]$tn[0].Name) { $mas = [int]$tn[0].Name; foreach ($p in $leidas['spain']) { if ($p[0] -eq 'Canarias.TV') { $p[1] += 3600 * $mas; $p[2] += 3600 * $mas } }; Write-Output ('Open-EPG: Televisión Canaria corregida {0:+0;-0} h' -f $mas) }
$ajuste = 0
$refG = if ($leidas['spain'].Count) { 'spain' } else { 'spain3' }
$ref = @{}; foreach ($p in $leidas[$refG]) { $k = "$($p[0])|$($p[3].Trim().ToLower())"; if (-not $ref[$k]) { $ref[$k] = New-Object Collections.ArrayList }; [void]$ref[$k].Add($p[1]) }
$difs = @{}
foreach ($p in $leidas['spain1']) {
    $k = "$($p[0])|$($p[3].Trim().ToLower())"; if (-not $ref[$k]) { continue }
    $mejor = $null; foreach ($a3 in $ref[$k]) { $d = $a3 - $p[1]; if ([math]::Abs($d) -le 10800 -and ($null -eq $mejor -or [math]::Abs($d) -lt [math]::Abs($mejor))) { $mejor = $d } }
    if ($null -ne $mejor -and $mejor % 900 -eq 0) { $difs[[long]$mejor] = 1 + [int]$difs[[long]$mejor] }
}
if ($difs.Count) { $top = $difs.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 1; if ($top.Value -ge 5) { $ajuste = [long]$top.Key } }
if ($ajuste) { Write-Output ("Open-EPG: spain1 corregida {0:+0;-0} min (medido con {1} programas de {2})" -f ($ajuste / 60), $top.Value, $refG) }
$finDe = @{}; $usadas = @{}
foreach ($guia in 'spain', 'spain3', 'spain1') {
    $mas = if ($guia -eq 'spain1') { $ajuste } else { 0 }
    $antes = @{} + $finDe
    foreach ($p in $leidas[$guia]) {
        $a = $p[1] + $mas; $b = $p[2] + $mas
        if ($b -le $desde -or $a -gt $hasta) { continue }
        $f0 = $antes[$p[0]]; if ($f0 -and $a -lt $f0 - 300) { continue }
        Mete $p[0] $a $b $p[3] ''; $usadas[$guia] = $true
        if (-not $finDe[$p[0]] -or $b -gt $finDe[$p[0]]) { $finDe[$p[0]] = $b }
    }
}
$fechaGuia = ''
$copiaHoy = Join-Path $copiaEpg 'spain.xml'
if ($usadas['spain'] -and (Test-Path $copiaHoy) -and (Get-Item $copiaHoy).LastWriteTime -ge (Get-Date).Date) { $fechaGuia = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss') }
else { $antesTele = LeeViejo 'tele.json'; if ($antesTele) { $fechaGuia = [string]$antesTele.guia }; Write-Output "Aviso tele: la guía de hoy no se ha podido bajar; se sigue con la anterior ($fechaGuia)" }
$rtve = 'https://www.rtve.es/play/guia-tve/'; $mediaset = 'https://www.mediasetinfinity.es/epg'
$guiaPropia = @{
    'La1.TV' = $rtve; 'La2.TV' = $rtve; 'TDP.TV' = $rtve; '24Horas.TV' = $rtve; 'Clan.TV' = $rtve
    'Antena 3.es' = 'https://www.antena3.com/programacion/'; 'laSexta.es' = 'https://www.lasexta.com/programacion/'; 'Neox.es' = 'https://neox.atresmedia.com/programacion/'
    'Nova.es' = 'https://nova.atresmedia.com/programacion/'; 'Mega.es' = 'https://mega.atresmedia.com/programacion/'; 'Atreseries.es' = 'https://atreseries.atresmedia.com/programacion/'
    'Telecinco.TV' = 'https://www.telecinco.es/programas/guia-tv/'; 'Cuatro.TV' = $mediaset; 'FDF.TV' = $mediaset; 'Energy.TV' = $mediaset; 'Divinity.TV' = $mediaset; 'Bemad.TV' = $mediaset; 'Boing.TV' = $mediaset
    'LaSeptima.TV' = 'https://laseptima.com/programacion/'; 'DKISS.TV' = 'https://www.dkiss.es/guia-tv/'; 'TEN.TV' = 'https://tentv.es/programacion/'; '13.TV' = 'https://www.cope.es/trecetv/programacion'
    'GOL.TV' = 'https://replaytv.es/programacion'; 'CanalSurA.TV' = 'https://www.canalsur.es/guia-programacion/canal-sur-television-79/'; 'AragonTV.TV' = 'https://www.aragonplay.es/aragontelevision/guia-tv'
    'TPA.TV' = 'https://www.rtpa.es/tpa-programacion'; 'IB3.TV' = 'https://ib3.org/programacio'; 'CMM.TV' = 'https://www.cmmedia.es/programacion/tv'; 'La7.TV' = 'https://www.cyltv.es/GuiaTV'
    'TV3.TV' = 'https://www.3cat.cat/tv3/programacio/canal-tv3/'; 'APUNT.TV' = 'https://www.apuntmedia.es/programacio/tv/hui'; 'TVGAL.TV' = 'https://www.crtvg.es/programacion-tv/tvg1'
    '7RM.TV' = 'https://www.la7tv.es/programacion/'; 'NaTV.TV' = 'https://www.navarratelevision.es/Programacion'; 'ETB2.TV' = 'https://www.eitb.eus/es/television/programacion/'
    'Telemadrid.TV' = 'https://www.telemadrid.es/programacion/'; '7Rioja.TV' = 'https://www.7rioja.tv/GuiaTV'
}
$soloGuia = 'Telemadrid.TV', '7Rioja.TV'
$viejo = LeeViejo 'tele.json'
$lista = New-Object Collections.ArrayList; $conProg = 0
foreach ($c in $canales) {
    $id = $c[0]; $l = $null
    if ($prog.ContainsKey($id) -and $prog[$id].Count) { $l = @($prog[$id] | Sort-Object { $_.a }) }
    elseif ($viejo) { $o = $viejo.canales | Where-Object { $_.i -eq $id } | Select-Object -First 1; if ($o) { $l = @($o.p | Where-Object { $_.b -gt $ahora }) } }
    if ($id -in $soloGuia) { $l = @() } elseif ($l) { $conProg++ } else { $l = @(); Write-Output "Aviso tele: $($c[1]) sin programación (sale con «Ver guía»)" }
    $unicos = New-Object Collections.ArrayList; $pos = @{}
    foreach ($p in @(if ($prog.ContainsKey($id) -and $l) { $prog[$id] } else { $l })) {
        if (-not $p) { continue }
        $h = [string]$p.a
        if (-not $pos.ContainsKey($h)) { $pos[$h] = $unicos.Add($p) }
        elseif ($p.t.Length -gt $unicos[$pos[$h]].t.Length -and $p.t.StartsWith($unicos[$pos[$h]].t, [StringComparison]::OrdinalIgnoreCase)) { $unicos[$pos[$h]] = $p }
    }
    $l = @($unicos | Sort-Object { $_.a })
    $l = @($l); for ($i = 0; $i -lt $l.Count - 1; $i++) { $k = $i + 1; while ($k -lt $l.Count -and $l[$k].a -le $l[$i].a) { $k++ }; if ($k -lt $l.Count -and $l[$i].b -gt $l[$k].a) { $l[$i].b = $l[$k].a } }
    $l = @($l | Where-Object { $_.b - $_.a -le 12 * 3600 })
    [void]$lista.Add([ordered]@{ i = $id; n = $c[1]; l = [string]$logos[$id]; w = [string]$webs[$id]; g = [string]$guiaPropia[$id]; p = $l })
}
if ($conProg -ge 10) { Guarda 'tele.json' ([ordered]@{ generado = $generado; guia = $fechaGuia; canales = $lista }) }
else { Write-Output "Aviso: solo $conProg canales con programación; no se cambia tele.json" }

}   # (fin de Televisión)
