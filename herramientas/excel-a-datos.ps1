# Lee datos/distribucion.xlsx y vuelve a escribir datos/distribucion.js
# (lo ejecuta "datos/Actualizar mapa de distribucion.bat" con doble clic).
# No necesita Excel instalado: lee el archivo directamente.
param([string]$Excel = "$PSScriptRoot\..\datos\distribucion.xlsx", [string]$Datos = "$PSScriptRoot\..\datos\distribucion.js")
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\comun-excel.ps1"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$inv = [Globalization.CultureInfo]::InvariantCulture
$avisos = New-Object System.Collections.Generic.List[string]

# ---------- Leer el libro (aunque este abierto en Excel) ----------
$ruta = [IO.Path]::GetFullPath($Excel)
if (-not (Test-Path $ruta)) { throw "No se encuentra el Excel: $ruta" }
$fs = [IO.File]::Open($ruta, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
$zip = New-Object IO.Compression.ZipArchive($fs, [IO.Compression.ZipArchiveMode]::Read)
function LeerXml([string]$nombre) {
  $e = $zip.GetEntry($nombre)
  if (-not $e) { return $null }
  $r = New-Object IO.StreamReader($e.Open(), [Text.Encoding]::UTF8)
  $x = New-Object Xml.XmlDocument
  $x.LoadXml($r.ReadToEnd()); $r.Close()
  return $x
}
$ns = New-Object Xml.XmlNamespaceManager((New-Object Xml.NameTable))
$ns.AddNamespace('m', 'http://schemas.openxmlformats.org/spreadsheetml/2006/main')
$ns.AddNamespace('r', 'http://schemas.openxmlformats.org/officeDocument/2006/relationships')
$ns.AddNamespace('p', 'http://schemas.openxmlformats.org/package/2006/relationships')

$compartidos = @()
$sst = LeerXml 'xl/sharedStrings.xml'
if ($sst) { $compartidos = @($sst.SelectNodes('//m:si', $ns) | ForEach-Object { ($_.SelectNodes('.//m:t', $ns) | ForEach-Object { $_.InnerText }) -join '' }) }

$libro = LeerXml 'xl/workbook.xml'
$rels = LeerXml 'xl/_rels/workbook.xml.rels'
$destinoDe = @{}
foreach ($r in $rels.SelectNodes('//p:Relationship', $ns)) { $destinoDe[$r.GetAttribute('Id')] = $r.GetAttribute('Target') }

# Devuelve las filas de una hoja como listas de textos (la primera fila son los titulos)
function Hoja([string]$nombre) {
  foreach ($s in $libro.SelectNodes('//m:sheet', $ns)) {
    if ((Normal $s.GetAttribute('name')) -ne (Normal $nombre)) { continue }
    $t = $destinoDe[$s.GetAttribute('id', 'http://schemas.openxmlformats.org/officeDocument/2006/relationships')]
    $t = $t.TrimStart('/')
    if (-not $t.StartsWith('xl/')) { $t = 'xl/' + $t }
    $x = LeerXml $t
    $filas = New-Object System.Collections.Generic.List[object]
    foreach ($row in $x.SelectNodes('//m:sheetData/m:row', $ns)) {
      $celdas = @{}; $max = -1
      foreach ($c in $row.SelectNodes('m:c', $ns)) {
        $i = ColIndice $c.GetAttribute('r')
        $tipo = $c.GetAttribute('t')
        $v = $c.SelectSingleNode('m:v', $ns)
        $txt = ''
        if ($tipo -eq 's' -and $v) { $txt = $compartidos[[int]$v.InnerText] }
        elseif ($tipo -eq 'inlineStr') { $txt = ($c.SelectNodes('.//m:t', $ns) | ForEach-Object { $_.InnerText }) -join '' }
        elseif ($v) { $txt = $v.InnerText }
        $celdas[$i] = ([string]$txt).Trim()
        if ($i -gt $max) { $max = $i }
      }
      $lista = @(); for ($i = 0; $i -le $max; $i++) { $lista += if ($celdas.ContainsKey($i)) { $celdas[$i] } else { '' } }
      $filas.Add($lista)
    }
    return ,$filas
  }
  throw "No se encuentra la hoja '$nombre' en el Excel."
}

# Indice de la columna cuyo titulo empieza con alguna de las palabras dadas
function Columna($titulos, [string[]]$claves, [int]$porDefecto) {
  for ($i = 0; $i -lt $titulos.Count; $i++) {
    $t = Normal $titulos[$i]
    foreach ($k in $claves) { if ($t.StartsWith($k)) { return $i } }
  }
  return $porDefecto
}
function Celda($fila, [int]$i) { if ($i -ge 0 -and $i -lt $fila.Count) { return [string]$fila[$i] } else { return '' } }
# Hoja que puede no estar (libros viejos): devuelve $null
function HojaOpcional([string]$nombre) { try { return ,(Hoja $nombre) } catch { return $null } }
function Numero([string]$s, [string]$que) {
  $s = $s.Trim().Replace(' ', '')
  if ($s -match '^-?\d+,\d+$') { $s = $s.Replace(',', '.') }
  $n = 0.0
  if (-not [double]::TryParse($s, [Globalization.NumberStyles]::Float, $inv, [ref]$n)) { $avisos.Add("Numero no valido en $que : '$s'"); return $null }
  return $n
}
function Coordenadas($lat, $lon, [string]$que) {
  if ($null -eq $lat -or $null -eq $lon) { return $null }
  # Si vinieron al reves (longitud primero), se acomodan
  if ($lat -lt -60 -and $lon -gt -60) { $t = $lat; $lat = $lon; $lon = $t; $avisos.Add("En $que la latitud y la longitud estaban invertidas: se acomodaron.") }
  if ($lat -gt 0) { $lat = -$lat }
  if ($lon -gt 0) { $lon = -$lon }
  if ($lat -lt -56 -or $lat -gt -21 -or $lon -lt -74 -or $lon -gt -53) { $avisos.Add("En $que las coordenadas ($lat, $lon) quedan fuera de Argentina: revisalas.") }
  return @($lat, $lon)
}
function Vacia($fila) { foreach ($c in $fila) { if ([string]$c -ne '') { return $false } }; return $true }

$d = @{}

# Textos
$f = Hoja 'Textos'
$d.textos = @{ sello = ''; antetitulo = ''; titulo = ''; bajada = ''; flujoTitulo = ''; flujoBajada = ''; flujoNota = ''; aereoNombre = ''; flujoOrigenNota = '' }
$claveDe = @{}; foreach ($k in @($d.textos.Keys)) { $claveDe[(Normal $k)] = $k }
$cc = Columna $f[0] @('campo') 0; $ct = Columna $f[0] @('texto') 1
for ($i = 1; $i -lt $f.Count; $i++) { $k = Normal (Celda $f[$i] $cc); if ($claveDe.ContainsKey($k)) { $d.textos[$claveDe[$k]] = Celda $f[$i] $ct } }

# Provincias y regiones
$f = Hoja 'Regiones'
$cn = Columna $f[0] @('region') 0; $cd = Columna $f[0] @('lead time desde', 'desde') 1; $ch = Columna $f[0] @('lead time hasta', 'hasta') 2; $cco = Columna $f[0] @('color') 3
$d.regiones = New-Object System.Collections.Generic.List[object]
for ($i = 1; $i -lt $f.Count; $i++) {
  if (Vacia $f[$i]) { continue }
  $col = (Celda $f[$i] $cco).Trim()
  if ($col -notmatch '^#?[0-9A-Fa-f]{6}$') { $avisos.Add("Color no valido en la region '$(Celda $f[$i] $cn)': '$col' (se usa gris)."); $col = '#8C8E96' }
  if (-not $col.StartsWith('#')) { $col = '#' + $col }
  $d.regiones.Add(@{ nombre = Celda $f[$i] $cn; desde = (Numero (Celda $f[$i] $cd) 'Regiones'); hasta = (Numero (Celda $f[$i] $ch) 'Regiones'); color = $col.ToUpperInvariant() })
}
$regionesNorm = @($d.regiones | ForEach-Object { Normal $_.nombre })

$f = Hoja 'Provincias'
$cp = Columna $f[0] @('provincia') 0; $cr = Columna $f[0] @('region') 1
$d.provincias = New-Object System.Collections.Generic.List[object]
for ($i = 1; $i -lt $f.Count; $i++) {
  if (Vacia $f[$i]) { continue }
  $reg = Celda $f[$i] $cr
  if ($reg -and ($regionesNorm -notcontains (Normal $reg))) { $avisos.Add("La provincia '$(Celda $f[$i] $cp)' tiene una region que no existe: '$reg'.") }
  $d.provincias.Add(@{ nombre = Celda $f[$i] $cp; region = $reg })
}
$provNorm = @($d.provincias | ForEach-Object { Normal $_.nombre })
function RevisarProvincia([string]$p, [string]$que) {
  if (($provNorm -notcontains (Normal $p)) -and (Normal $p) -notmatch 'ciudad|caba|capital federal') { $avisos.Add("En $que la provincia '$p' no figura en la hoja Provincias.") }
}

# Bases
$f = Hoja 'Bases'
$cn = Columna $f[0] @('nombre') 0; $cp = Columna $f[0] @('provincia') 1; $cla = Columna $f[0] @('lat') 2; $clo = Columna $f[0] @('lon') 3; $cde = Columna $f[0] @('detalle') 4; $cce = Columna $f[0] @('centro') -1
$d.bases = New-Object System.Collections.Generic.List[object]
for ($i = 1; $i -lt $f.Count; $i++) {
  if (Vacia $f[$i]) { continue }
  $n = Celda $f[$i] $cn
  $c = Coordenadas (Numero (Celda $f[$i] $cla) "la base '$n'") (Numero (Celda $f[$i] $clo) "la base '$n'") "la base '$n'"
  if (-not $c) { continue }
  RevisarProvincia (Celda $f[$i] $cp) "la base '$n'"
  $d.bases.Add(@{ nombre = $n; provincia = Celda $f[$i] $cp; lat = $c[0]; lon = $c[1]; detalle = Celda $f[$i] $cde; centro = Celda $f[$i] $cce })
}
$basesNorm = @($d.bases | ForEach-Object { Normal $_.nombre })

# Conexiones entre bases
$f = Hoja 'Entre bases'
$cd = Columna $f[0] @('desde') 0; $ch = Columna $f[0] @('hasta') 1; $ci = Columna $f[0] @('ida') 2
$d.entreBases = New-Object System.Collections.Generic.List[object]
for ($i = 1; $i -lt $f.Count; $i++) {
  if (Vacia $f[$i]) { continue }
  $a = Celda $f[$i] $cd; $b = Celda $f[$i] $ch
  if ($basesNorm -notcontains (Normal $a) -or $basesNorm -notcontains (Normal $b)) { $avisos.Add("La conexion '$a' -> '$b' usa una base que no esta en la hoja Bases (se omite)."); continue }
  $iv = (Normal (Celda $f[$i] $ci)) -match '^(si|s|x|1|true|verdadero)$'
  $d.entreBases.Add(@{ desde = $a; hasta = $b; idaYVuelta = $iv })
}

# Destinos
$f = Hoja 'Destinos'
$cc = Columna $f[0] @('ciudad') 0; $cp = Columna $f[0] @('provincia') 1; $cla = Columna $f[0] @('lat') 2; $clo = Columna $f[0] @('lon') 3; $cs = Columna $f[0] @('sale', 'desde') 4; $ct = Columna $f[0] @('tipo') 5
$d.destinos = New-Object System.Collections.Generic.List[object]
for ($i = 1; $i -lt $f.Count; $i++) {
  if (Vacia $f[$i]) { continue }
  $n = Celda $f[$i] $cc
  $c = Coordenadas (Numero (Celda $f[$i] $cla) "el destino '$n'") (Numero (Celda $f[$i] $clo) "el destino '$n'") "el destino '$n'"
  if (-not $c) { continue }
  $desde = Celda $f[$i] $cs
  if ($basesNorm -notcontains (Normal $desde)) { $avisos.Add("El destino '$n' sale desde '$desde', que no esta en la hoja Bases (se omite)."); continue }
  RevisarProvincia (Celda $f[$i] $cp) "el destino '$n'"
  $tipo = if ((Normal (Celda $f[$i] $ct)).StartsWith('prop')) { 'propio' } else { 'redespacho' }
  $d.destinos.Add(@{ ciudad = $n; provincia = Celda $f[$i] $cp; lat = $c[0]; lon = $c[1]; desde = $desde; tipo = $tipo })
}

# "Socio estrategico" (antes "Redespachante": se aceptan las dos palabras)
function EsSocio([string]$s) { $n = Normal $s; return ($n.StartsWith('socio') -or $n.StartsWith('redesp')) }
# "Aeropuerto" (o "aereo"): el flujograma lo dibuja con un avion
function EsAereo([string]$s) { $n = Normal $s; return ($n.StartsWith('aeropuerto') -or $n.StartsWith('aereo')) }

# Flujos (los flujogramas). Cada fila es una flecha: Sale desde (base) -> Pasa por (nada, una
# base o "Socio estrategico") -> Llega a (un texto, una base o "Socio estrategico"), y a que provincias atiende.
$d.flujos = New-Object System.Collections.Generic.List[object]
$f = HojaOpcional 'Flujos'
if ($f) {
  $ce = Columna $f[0] @('esquema') 0; $cs = Columna $f[0] @('sale', 'desde') 1; $cpp = Columna $f[0] @('pasa') 2; $cl = Columna $f[0] @('llega') 3; $cpr = Columna $f[0] @('provincia') 4
  $esquema = ''
  for ($i = 1; $i -lt $f.Count; $i++) {
    if (Vacia $f[$i]) { continue }
    $e = Celda $f[$i] $ce; if ($e) { $esquema = $e }     # si se deja vacio, sigue el esquema de arriba
    $de = Celda $f[$i] $cs; $pp = Celda $f[$i] $cpp; $ll = Celda $f[$i] $cl
    $fila = "la fila $($i + 1) de Flujos"
    if ($basesNorm -notcontains (Normal $de)) { $avisos.Add("En $fila, 'Sale desde' tiene que ser una base de la hoja Bases ('$de'). Se omite."); continue }
    if ($pp -and -not (EsSocio $pp) -and -not (EsAereo $pp) -and $basesNorm -notcontains (Normal $pp)) { $avisos.Add("En $fila, 'Pasa por' tiene que quedar vacio, ser una base o decir Socio estrategico o Aeropuerto ('$pp')."); }
    if (-not $ll) { $avisos.Add("En $fila falta 'Llega a'. Se omite."); continue }
    $provs = @(([string](Celda $f[$i] $cpr)) -split '[,;/]' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    foreach ($p in $provs) { RevisarProvincia $p $fila }
    $d.flujos.Add(@{ esquema = $esquema; desde = $de; pasaPor = $pp; llegaA = $ll; provincias = $provs })
  }
}
# Envios aereos (pedidos urgentes): cada fila es un vuelo desde una base hasta una provincia
# (a la ciudad de "Ciudad" si esta en Destinos; si no, a la primera ciudad de esa provincia).
# Las filas repetidas se juntan en una sola.
$d.aereos = New-Object System.Collections.Generic.List[object]
$f = HojaOpcional 'Aereos'
if ($f) {
  $cp = Columna $f[0] @('provincia') 0; $cc = Columna $f[0] @('ciudad', 'destino') 1; $cs = Columna $f[0] @('sale', 'desde') 2; $ch = Columna $f[0] @('lead', 'horas', 'lt') 3
  $vistos = @{}
  for ($i = 1; $i -lt $f.Count; $i++) {
    if (Vacia $f[$i]) { continue }
    $fila = "la fila $($i + 1) de Aereos"
    $p = Celda $f[$i] $cp
    if (-not $p) { $avisos.Add("En $fila falta la provincia. Se omite."); continue }
    RevisarProvincia $p $fila
    $de = Celda $f[$i] $cs
    if ($basesNorm -notcontains (Normal $de)) { $avisos.Add("En $fila, 'Sale desde' tiene que ser una base de la hoja Bases ('$de'). Se omite."); continue }
    $ci = Celda $f[$i] $cc
    if ($ci -and -not @($d.destinos | Where-Object { (Normal $_.ciudad) -eq (Normal $ci) }).Count) { $avisos.Add("En $fila la ciudad '$ci' no esta en la hoja Destinos: el vuelo va a la primera ciudad de $p.") }
    $h = Numero (Celda $f[$i] $ch) $fila
    if ($null -eq $h) { continue }
    $clave = (Normal $p) + '|' + (Normal $ci) + '|' + (Normal $de)
    if ($vistos.ContainsKey($clave)) { continue }
    $vistos[$clave] = $true
    $d.aereos.Add(@{ provincia = $p; ciudad = $ci; desde = $de; horas = $h })
  }
}

# Revision: cada destino del mapa deberia estar en algun flujo (misma base y mismo tipo)
if ($d.flujos.Count) {
  foreach ($x in $d.destinos) {
    $ok = $false
    foreach ($fl in $d.flujos) {
      $redesp = (EsSocio $fl.pasaPor) -or (EsSocio $fl.llegaA)
      if (EsAereo $fl.pasaPor) { continue }     # los vuelos van aparte (hoja Aereos)
      $ultima = if ($fl.pasaPor -and -not (EsSocio $fl.pasaPor)) { $fl.pasaPor } else { $fl.desde }
      $atiende = @($fl.provincias | ForEach-Object { Normal $_ }) -contains (Normal $x.provincia)
      if ($atiende -and (Normal $ultima) -eq (Normal $x.desde) -and ($redesp -eq ($x.tipo -eq 'redespacho'))) { $ok = $true; break }
    }
    if (-not $ok) { $avisos.Add("El destino '$($x.ciudad)' ($($x.provincia), $($x.tipo) desde $($x.desde)) no aparece en ningun flujo de la hoja Flujos.") }
  }
}

$zip.Dispose(); $fs.Dispose()

EscribirDatosJs $d ([IO.Path]::GetFullPath($Datos))
$prop = @($d.destinos | Where-Object { $_.tipo -eq 'propio' }).Count
''
'Listo: mapa de distribucion actualizado.'
"  $($d.bases.Count) bases, $($d.entreBases.Count) conexiones entre bases"
"  $prop destinos propios, $($d.destinos.Count - $prop) destinos con socios estrategicos"
"  $($d.regiones.Count) regiones, $($d.provincias.Count) provincias"
"  $($d.flujos.Count) flechas en los flujogramas"
"  $($d.aereos.Count) envios aereos"
if ($avisos.Count) {
  ''
  'ATENCION, revisa esto en el Excel:'
  foreach ($a in $avisos) { '  - ' + $a }
}
