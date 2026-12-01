# Arma "Mapa y Adaptabilidad - CARGO.pptx" con PowerPoint (formas y textos editables)
param([string]$Raiz = 'C:\Users\legonzalez\Desktop\Presentacion-CARGO', [string]$Salida = '', [string]$Capturas = '')
$ErrorActionPreference = 'Stop'
if (-not $Salida) { $Salida = Join-Path $Raiz 'Mapa y Adaptabilidad - CARGO.pptx' }
Add-Type -AssemblyName System.Web.Extensions
$ser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$ser.MaxJsonLength = 50000000

# ---------- Datos de la presentación ----------
function LeerObjeto([string]$ruta, [string]$var) {
  $t = [IO.File]::ReadAllText($ruta, [Text.Encoding]::UTF8)
  $i = $t.IndexOf('{', $t.IndexOf($var)); $f = $t.LastIndexOf('}')
  $o = $t.Substring($i, $f - $i + 1)
  $o = [regex]::Replace($o, '([{,]\s*)([A-Za-z_]\w*)\s*:', '$1"$2":')
  $o = [regex]::Replace($o, ',\s*([}\]])', '$1')
  return $ser.DeserializeObject($o)
}
$GEO = LeerObjeto (Join-Path $Raiz 'slides\servicio-a-medida\mapa-argentina.js') 'window.MAPA_ARGENTINA'
$MALV = (LeerObjeto (Join-Path $Raiz 'compartido\malvinas.js') 'window.MALVINAS')['detalle']
$D = LeerObjeto (Join-Path $Raiz 'datos\distribucion.js') 'window.DISTRIBUCION'
# de estructura.js solo el bloque "adaptabilidad" (el archivo tiene comentarios)
$tE = [IO.File]::ReadAllText((Join-Path $Raiz 'datos\estructura.js'), [Text.Encoding]::UTF8)
$iE = $tE.IndexOf('{', $tE.IndexOf('adaptabilidad: {')); $nivel = 0; $fE = $iE
for ($j = $iE; $j -lt $tE.Length; $j++) { if ($tE[$j] -eq '{') { $nivel++ } elseif ($tE[$j] -eq '}') { $nivel--; if ($nivel -eq 0) { $fE = $j; break } } }
$oE = $tE.Substring($iE, $fE - $iE + 1)
$oE = [regex]::Replace($oE, '([{,]\s*)([A-Za-z_]\w*)\s*:', '$1"$2":'); $oE = [regex]::Replace($oE, ',\s*([}\]])', '$1')
$A = $ser.DeserializeObject($oE)

function Normal([string]$s) {
  if ($null -eq $s) { return '' }
  $d = $s.Trim().ToLowerInvariant().Normalize([Text.NormalizationForm]::FormD)
  $sb = New-Object System.Text.StringBuilder
  foreach ($c in $d.ToCharArray()) { if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($c) -ne 'NonSpacingMark') { [void]$sb.Append($c) } }
  return (($sb.ToString() -replace '^provincia de ', '') -split ',')[0].Trim()
}

# ---------- Colores ----------
function RGBc([string]$hex) { $h = $hex.TrimStart('#'); return [int]("0x" + $h.Substring(0, 2)) + [int]("0x" + $h.Substring(2, 2)) * 256 + [int]("0x" + $h.Substring(4, 2)) * 65536 }
function Mezcla([string]$a, [string]$b, [double]$t) {
  $ca = @(0, 2, 4) | ForEach-Object { [int]("0x" + $a.TrimStart('#').Substring($_, 2)) }
  $cb = @(0, 2, 4) | ForEach-Object { [int]("0x" + $b.TrimStart('#').Substring($_, 2)) }
  return '#' + ((0..2 | ForEach-Object { '{0:X2}' -f [int][Math]::Round($ca[$_] + ($cb[$_] - $ca[$_]) * $t) }) -join '')
}
$ROJO = '#EF4529'; $GRIS = '#3A3A3A'; $CREMA = '#FFFBF3'; $AMBAR = '#F4A127'; $AEREO = '#4F8099'; $BLANCO = '#FFFFFF'

# ---------- Ayudas de PowerPoint ----------
function Texto($s, [string]$txt, [double]$l, [double]$t, [double]$w, [double]$h, [string]$fuente, [double]$tam, [string]$color, [int]$alin = 1, [double]$esp = 0, [switch]$negrita, [switch]$abajo) {
  $sh = $s.Shapes.AddTextbox(1, $l, $t, $w, $h)
  $tf = $sh.TextFrame
  $tf.WordWrap = -1; $tf.AutoSize = 0
  $tf.MarginLeft = 0; $tf.MarginRight = 0; $tf.MarginTop = 0; $tf.MarginBottom = 0
  $tf.VerticalAnchor = $(if ($abajo) { 4 } else { 1 })
  # **negrita**: esos tramos van en Inter SemiBold (o negrita si la fuente es otra)
  $partes = [regex]::Split($txt, '\*\*'); $plano = ($partes -join '')
  $tf.TextRange.Text = $plano
  $r = $tf.TextRange
  $r.Font.Name = $fuente; $r.Font.Size = $tam; $r.Font.Color.RGB = (RGBc $color); $r.Font.Bold = $(if ($negrita) { -1 } else { 0 })
  $r.ParagraphFormat.Alignment = $alin
  $r.ParagraphFormat.SpaceWithin = 1.0
  if ($esp) { $sh.TextFrame2.TextRange.Font.Spacing = $esp }
  $pos = 1
  for ($k = 0; $k -lt $partes.Count; $k++) {
    if ($k % 2 -eq 1 -and $partes[$k].Length) {
      $c = $r.Characters($pos, $partes[$k].Length)
      if ($fuente -like 'Inter*') { $c.Font.Name = 'Inter SemiBold' } else { $c.Font.Bold = -1 }
    }
    $pos += $partes[$k].Length
  }
  return $sh
}
function Puntos($lista) {
  $n = $lista.Count; $arr = New-Object 'single[,]' $n, 2
  for ($i = 0; $i -lt $n; $i++) { $arr[$i, 0] = [single]$lista[$i][0]; $arr[$i, 1] = [single]$lista[$i][1] }
  return , $arr
}
function Linea($sh, [string]$color, [double]$grosor, [int]$trazo = 1, [double]$transp = 0) {
  $sh.Line.Visible = -1; $sh.Line.ForeColor.RGB = (RGBc $color); $sh.Line.Weight = $grosor; $sh.Line.DashStyle = $trazo; $sh.Line.Transparency = $transp
}
function SinLinea($sh) { $sh.Line.Visible = 0 }
function Relleno($sh, [string]$color, [double]$transp = 0) { $sh.Fill.Visible = -1; $sh.Fill.Solid(); $sh.Fill.ForeColor.RGB = (RGBc $color); $sh.Fill.Transparency = $transp }
function SinRelleno($sh) { $sh.Fill.Visible = 0 }
function Sombra($sh, [double]$blur = 14, [double]$dy = 6, [double]$transp = .8, [string]$color = '#78281A') {
  $sh.Shadow.Visible = -1; $sh.Shadow.ForeColor.RGB = (RGBc $color); $sh.Shadow.Blur = $blur
  $sh.Shadow.OffsetX = 0; $sh.Shadow.OffsetY = $dy; $sh.Shadow.Transparency = $transp; $sh.Shadow.Size = 100
}
function Caja($s, [double]$l, [double]$t, [double]$w, [double]$h, [string]$color, [double]$radio = .12) {
  $sh = $s.Shapes.AddShape(5, $l, $t, $w, $h); $sh.Adjustments.Item(1) = $radio
  Relleno $sh $color; SinLinea $sh; return $sh
}
function Circulo($s, [double]$cx, [double]$cy, [double]$d, [string]$color, [double]$transp = 0) {
  $sh = $s.Shapes.AddShape(9, $cx - $d / 2, $cy - $d / 2, $d, $d); Relleno $sh $color $transp; SinLinea $sh; return $sh
}
# curva de A a B que se arquea hacia un costado (la misma de la web): devuelve los 4 puntos de una Bézier cúbica
function Curva([double]$ax, [double]$ay, [double]$bx, [double]$by, [double]$arco, [double]$recorte) {
  $dx = $bx - $ax; $dy = $by - $ay
  $qx = ($ax + $bx) / 2 - $dy * $arco; $qy = ($ay + $by) / 2 + $dx * $arco
  $tx = $bx - $qx; $ty = $by - $qy; $tl = [Math]::Sqrt($tx * $tx + $ty * $ty); if ($tl -eq 0) { $tl = 1 }
  $ex = $bx - $tx / $tl * $recorte; $ey = $by - $ty / $tl * $recorte
  return @(@($ax, $ay), @(($ax + 2 / 3 * ($qx - $ax)), ($ay + 2 / 3 * ($qy - $ay))), @(($ex + 2 / 3 * ($qx - $ex)), ($ey + 2 / 3 * ($qy - $ey))), @($ex, $ey), @($qx, $qy))
}
function Franjitas($s, [double]$l, [double]$t) {
  foreach ($k in 0..2) {
    $sh = $s.Shapes.AddShape(7, $l + $k * 6.2, $t, 5.2, 9)   # paralelogramo
    $sh.Adjustments.Item(1) = .35
    Relleno $sh $(if ($k -eq 2) { $GRIS } else { $ROJO }); SinLinea $sh
  }
}
$AVION = @(@(5.2, 0), @(4.9, -.65), @(3.6, -.9), @(1.2, -.9), @(-1.2, -4.8), @(-2.5, -4.8), @(-1, -.9), @(-3.4, -.9), @(-4.5, -2.3), @(-5.4, -2.3), @(-4.8, 0), @(-5.4, 2.3), @(-4.5, 2.3), @(-3.4, .9), @(-1, .9), @(-2.5, 4.8), @(-1.2, 4.8), @(1.2, .9), @(3.6, .9), @(4.9, .65), @(5.2, 0))
function Avion($s, [double]$cx, [double]$cy, [double]$ang, [double]$esc, [string]$color) {
  $c = [Math]::Cos($ang); $si = [Math]::Sin($ang)
  $p = @($AVION | ForEach-Object { , @(($cx + ($_[0] * $c - $_[1] * $si) * $esc), ($cy + ($_[0] * $si + $_[1] * $c) * $esc)) })
  $sh = $s.Shapes.AddPolyline((Puntos $p)); Relleno $sh $color; Linea $sh $BLANCO .75; return $sh
}
function Deposito($s, [double]$cx, [double]$cy, [double]$tam) {
  $k = $tam / 24; $x0 = $cx - 12 * $k; $y0 = $cy - 12 * $k
  $P = { param($x, $y) , @(($x0 + $x * $k), ($y0 + $y * $k)) }
  $casa = $s.Shapes.AddPolyline((Puntos @((& $P 12 2), (& $P 22.5 8), (& $P 22.5 22), (& $P 1.5 22), (& $P 1.5 8), (& $P 12 2))))
  Relleno $casa $ROJO; Linea $casa $BLANCO .9
  $puerta = $s.Shapes.AddShape(1, $x0 + 6 * $k, $y0 + 12 * $k, 12 * $k, 10 * $k); Relleno $puerta $BLANCO; SinLinea $puerta
  foreach ($yy in 14, 18) { $f = $s.Shapes.AddShape(1, $x0 + 6 * $k, $y0 + $yy * $k, 12 * $k, 2 * $k); Relleno $f $ROJO; SinLinea $f }
}

# ---------- PowerPoint ----------
$pp = New-Object -ComObject PowerPoint.Application
$pres = $pp.Presentations.Add(0)
$pres.PageSetup.SlideWidth = 960; $pres.PageSetup.SlideHeight = 540
function NuevaDiapositiva() {
  $s = $pres.Slides.Add($pres.Slides.Count + 1, 12)
  $s.FollowMasterBackground = 0; $s.Background.Fill.Solid(); $s.Background.Fill.ForeColor.RGB = (RGBc $CREMA)
  return $s
}
$logo = Join-Path $Raiz 'img\marca\logo-cargo.svg'
function Logo($s) { try { [void]$s.Shapes.AddPicture($logo, 0, -1, 852, 24, 64, 32) } catch { } }

# =====================================================================
# 1. MAPA "Llegamos a todo el país"
# =====================================================================
$s = NuevaDiapositiva
$RAD = [Math]::PI / 180
function Merc([double]$lon, [double]$lat) { return @($lon, (-[Math]::Log([Math]::Tan([Math]::PI / 4 + $lat * $RAD / 2)) / $RAD)) }
$mnx = 1e9; $mxx = -1e9; $mny = 1e9; $mxy = -1e9
foreach ($k in $GEO.Keys) { foreach ($r in $GEO[$k]['anillos']) { foreach ($pt in $r) { $m = Merc $pt[0] $pt[1]; if ($m[0] -lt $mnx) { $mnx = $m[0] }; if ($m[0] -gt $mxx) { $mxx = $m[0] }; if ($m[1] -lt $mny) { $mny = $m[1] }; if ($m[1] -gt $mxy) { $mxy = $m[1] } } } }
$MAPA_T = 26; $MAPA_H = 488; $ESC = $MAPA_H / ($mxy - $mny); $MAPA_L = 92
function Plano([double]$lon, [double]$lat) { $m = Merc $lon $lat; return @(($MAPA_L + ($m[0] - $mnx) * $ESC), ($MAPA_T + ($m[1] - $mny) * $ESC)) }

# regiones
$REG = @{}; foreach ($r in $D['regiones']) { $REG[(Normal $r['nombre'])] = $r }
$regionDe = @{}; foreach ($p in $D['provincias']) { $regionDe[(Normal $p['nombre'])] = $REG[(Normal $p['region'])] }

# provincias (vidrio blanco con el tinte de su zona) y las Malvinas
foreach ($k in $GEO.Keys) {
  $reg = $regionDe[(Normal $GEO[$k]['nombre'])]
  $color = $(if ($reg) { Mezcla $reg['color'] $BLANCO .74 } else { '#F3ECE4' })
  foreach ($r in $GEO[$k]['anillos']) {
    $p = @($r | ForEach-Object { , (Plano $_[0] $_[1]) }); $p += , $p[0]
    $sh = $s.Shapes.AddPolyline((Puntos $p)); Relleno $sh $color; Linea $sh $BLANCO .9
  }
}
foreach ($r in $MALV) {
  $p = @($r | ForEach-Object { , (Plano $_[0] $_[1]) }); $p += , $p[0]
  $sh = $s.Shapes.AddPolyline((Puntos $p)); Relleno $sh (Mezcla '#759AAB' $BLANCO .74); Linea $sh $BLANCO .6
}

# bases y destinos
$bases = @{}; foreach ($b in $D['bases']) { $bases[(Normal $b['nombre'])] = @{ nombre = $b['nombre']; xy = (Plano $b['lon'] $b['lat']); prov = (Normal $b['provincia']) } }
$destinos = @($D['destinos'] | ForEach-Object { @{ ciudad = $_['ciudad']; prov = (Normal $_['provincia']); xy = (Plano $_['lon'] $_['lat']); base = $bases[(Normal $_['desde'])]; propio = ($_['tipo'] -eq 'propio') } } | Where-Object { $_.base })

function Ruta($ini, $fin, [double]$arco, [double]$recorte, [string]$color, [double]$grosor, [int]$trazo = 1, [switch]$flecha, [double]$transp = 0) {
  $c = Curva $ini[0] $ini[1] $fin[0] $fin[1] $arco $recorte
  $sh = $s.Shapes.AddCurve((Puntos @($c[0], $c[1], $c[2], $c[3])))
  SinRelleno $sh; Linea $sh $color $grosor $trazo $transp
  if ($flecha) { try { $sh.Line.EndArrowheadStyle = 2; $sh.Line.EndArrowheadLength = 1; $sh.Line.EndArrowheadWidth = 1 } catch { Write-Host ("Sin flecha: " + (($c[0..3] | ForEach-Object { "{0:N1},{1:N1}" -f $_[0], $_[1] }) -join " ")) } }
  return $c
}
# socios estratégicos (abajo), red propia, rutas entre bases y vuelos
foreach ($de in ($destinos | Where-Object { -not $_.propio })) { [void](Ruta $de.base.xy $de.xy .13 4 $AMBAR .9 1 -flecha -transp .15) }
foreach ($de in ($destinos | Where-Object { $_.propio })) { [void](Ruta $de.base.xy $de.xy .13 4 $ROJO 1.1 1 -flecha) }
foreach ($e in $D['entreBases']) { $ba = $bases[(Normal $e['desde'])]; $bb = $bases[(Normal $e['hasta'])]; if ($ba -and $bb) { [void](Ruta $ba.xy $bb.xy .16 9 $ROJO 2 1 -flecha) } }
$aereos = @()
foreach ($ae in $D['aereos']) {
  $base = $bases[(Normal $ae['desde'])]; $aqui = @($destinos | Where-Object { $_.prov -eq (Normal $ae['provincia']) })
  $lleg = $aqui | Where-Object { $ae['ciudad'] -and (Normal $_.ciudad) -eq (Normal $ae['ciudad']) } | Select-Object -First 1
  if (-not $lleg) { $lleg = $aqui | Select-Object -First 1 }
  if ($base -and $lleg) { $aereos += , @{ base = $base; dest = $lleg; horas = $ae['horas']; prov = $ae['provincia'] } }
}
$t = .58
foreach ($ae in $aereos) {
  $c = Ruta $ae.base.xy $ae.dest.xy -.2 5 $AEREO 1.1 3 -flecha
  # avión sobre la curva (en la Bézier cuadrática original)
  $p0 = $ae.base.xy; $q = $c[4]; $p2 = $ae.dest.xy
  $x = (1 - $t) * (1 - $t) * $p0[0] + 2 * (1 - $t) * $t * $q[0] + $t * $t * $p2[0]; $y = (1 - $t) * (1 - $t) * $p0[1] + 2 * (1 - $t) * $t * $q[1] + $t * $t * $p2[1]
  $dx = 2 * (1 - $t) * ($q[0] - $p0[0]) + 2 * $t * ($p2[0] - $q[0]); $dy = 2 * (1 - $t) * ($q[1] - $p0[1]) + 2 * $t * ($p2[1] - $q[1])
  [void](Avion $s $x $y ([Math]::Atan2($dy, $dx)) 1.15 $AEREO)
}
foreach ($de in $destinos) {
  $col = $(if ($de.propio) { $ROJO } else { $AMBAR })
  [void](Circulo $s $de.xy[0] $de.xy[1] 9 $col .78)
  $c = Circulo $s $de.xy[0] $de.xy[1] 5 $col; Linea $c $BLANCO 1
}
# bases con su nombre
foreach ($b in $bases.Values) {
  [void](Circulo $s $b.xy[0] $b.xy[1] 30 $ROJO .85)
  Deposito $s $b.xy[0] ($b.xy[1] - 3) 15
}
# nombre de cada base en una pastillita blanca (se lee aunque pase una ruta por debajo)
$nombresBase = @{ 'cordoba' = @(-34, -2); 'rosario' = @(30, -14); 'buenos aires' = @(42, 2) }
foreach ($k in $bases.Keys) {
  $b = $bases[$k]; $o = $nombresBase[$k]; if (-not $o) { $o = @(36, 0) }
  $w = $b.nombre.Length * 4.3 + 12
  $pl = Caja $s ($b.xy[0] + $o[0] - $w / 2) ($b.xy[1] + $o[1] - 6.5) $w 13 $BLANCO .5; $pl.Fill.Transparency = .08; Sombra $pl 6 1.5 .85
  $tf = $pl.TextFrame; $tf.MarginLeft = 0; $tf.MarginRight = 0; $tf.MarginTop = 0; $tf.MarginBottom = 0; $tf.WordWrap = 0; $tf.VerticalAnchor = 3
  $tf.TextRange.Text = $b.nombre; $tf.TextRange.Font.Name = 'Inter SemiBold'; $tf.TextRange.Font.Size = 7.5; $tf.TextRange.Font.Color.RGB = (RGBc $GRIS); $tf.TextRange.ParagraphFormat.Alignment = 2
}

# ---- Panel de la derecha ----
$X0 = 452; $AN = 456
Franjitas $s $X0 38
[void](Texto $s 'RED DE DISTRIBUCIÓN' ($X0 + 24) 37 300 12 'Inter SemiBold' 9.5 $ROJO 1 2.2)
[void](Texto $s 'Llegamos a todo el país' $X0 54 $AN 50 'Oswald' 38 $GRIS 1 0 -negrita)
[void](Texto $s 'Una **red propia** que une nuestros centros logísticos y una red de **socios estratégicos** que extiende la cobertura a cada región, con tiempos de entrega definidos.' $X0 108 ($AN - 20) 40 'Inter Light' 11.5 $GRIS)
Logo $s

# leyenda: cómo llegamos (2 × 2)
$nProp = @($destinos | Where-Object { $_.propio }).Count; $nSoc = $destinos.Count - $nProp
$hsAereo = (@($aereos | ForEach-Object { $_.horas }) | Sort-Object -Unique) -join '–'
$provsAereo = (@($aereos | ForEach-Object { $_.prov })) -join ', '
$items = @(
  @{ t = 'Red propia'; s = "$($bases.Count) bases · $($nProp + $D['entreBases'].Count) rutas"; tipo = 'propio' },
  @{ t = 'Socios estratégicos'; s = "$nSoc destinos en todo el país"; tipo = 'socio' },
  @{ t = 'Urgentes aéreos'; s = "Lead time: $hsAereo h · desde Buenos Aires"; tipo = 'aereo' },
  @{ t = 'Bases propias'; s = (@($D['bases'] | ForEach-Object { $_['nombre'] }) -join ' · '); tipo = 'base' }
)
$LY = 160
$fondoLey = Caja $s ($X0 - 4) ($LY - 8) $AN 92 $BLANCO .14; $fondoLey.Fill.Transparency = .15; Sombra $fondoLey 18 8 .86
for ($i = 0; $i -lt 4; $i++) {
  $it = $items[$i]; $cx = $X0 + 12 + ($i % 2) * 226; $cy = $LY + 12 + [Math]::Floor($i / 2) * 40
  switch ($it.tipo) {
    'propio' { $l = $s.Shapes.AddLine($cx, $cy + 6, $cx + 30, $cy + 6); Linea $l $ROJO 1.8; $l.Line.EndArrowheadStyle = 2 }
    'socio' { $l = $s.Shapes.AddLine($cx, $cy + 6, $cx + 30, $cy + 6); Linea $l $AMBAR 1.8; $l.Line.EndArrowheadStyle = 2 }
    'aereo' { $l = $s.Shapes.AddLine($cx, $cy + 6, $cx + 30, $cy + 6); Linea $l $AEREO 1.6 3; $l.Line.EndArrowheadStyle = 2; [void](Avion $s ($cx + 14) ($cy + 6) 0 1.2 $AEREO) }
    'base' { Deposito $s ($cx + 14) ($cy + 5) 17 }
  }
  [void](Texto $s $it.t ($cx + 40) ($cy - 2) 180 14 'Oswald' 12.5 $GRIS 1 0 -negrita)
  [void](Texto $s $it.s ($cx + 40) ($cy + 13) 180 12 'Inter' 8.5 '#6B6B6B')
}

# tiempos de entrega por zona
$TY = 270
[void](Texto $s 'Tiempos de entrega por zona' $X0 $TY 300 22 'Oswald' 17 $GRIS 1 0 -negrita)
[void](Texto $s 'Lead time en horas desde la expedición' $X0 ($TY + 23) 300 12 'Inter Light' 9 '#7A7A7A')
$BX = $X0 + 170; $BW = 228; $MAXH = 144
foreach ($h in 0, 24, 48, 72, 96, 120, 144) {
  [void](Texto $s "$h" ($BX + $h / $MAXH * $BW - 10) ($TY + 40) 20 10 'Oswald' 7.5 '#9A9A9A' 2)
}
# por lead time; con el mismo, en el orden del Excel (Centro primero)
$orden = 0; $filas = @($D['regiones'] | ForEach-Object { [pscustomobject]@{ r = $_; d = [double]$_['desde']; h = [double]$_['hasta']; o = ($orden++) } } | Sort-Object d, h, o | ForEach-Object { $_.r })
$provDe = @{}; foreach ($p in $D['provincias']) { $k = Normal $p['region']; if (-not $provDe[$k]) { $provDe[$k] = @() }; $provDe[$k] += $p['nombre'] }
$RY = $TY + 56; $RH = 29
for ($i = 0; $i -le $filas.Count; $i++) {
  $y = $RY + $i * $RH
  $sep = $s.Shapes.AddLine($X0, $y - 4, $X0 + $AN - 8, $y - 4); Linea $sep $GRIS .5 1 .88
  if ($i -lt $filas.Count) {
    $r = $filas[$i]; $col = $r['color']; $nom = $r['nombre']; $sub = (@($provDe[(Normal $nom)]) | Sort-Object) -join ', '; $d0 = [double]$r['desde']; $d1 = [double]$r['hasta']; $txtH = "$($r['desde'])–$($r['hasta']) h"
    $q = Caja $s $X0 ($y + 2) 8 8 $col .25
  } else {
    $col = $AEREO; $nom = 'Urgentes aéreos'; $sub = $provsAereo; $d0 = 0; $d1 = [double]($aereos | ForEach-Object { $_.horas } | Measure-Object -Maximum).Maximum; $txtH = "$d1 h"
    [void](Avion $s ($X0 + 4) ($y + 6) (-35 * $RAD) .85 $AEREO)
  }
  [void](Texto $s $nom ($X0 + 14) ($y - 1) 150 14 'Oswald' 11.5 $GRIS 1 0 -negrita)
  $st = Texto $s $sub ($X0 + 14) ($y + 12) 150 10 'Inter' 6.5 '#8A8A8A'; $st.TextFrame.WordWrap = 0
  foreach ($h in 0, 24, 48, 72, 96, 120, 144) { $g = $s.Shapes.AddLine($BX + $h / $MAXH * $BW, $y + 1, $BX + $h / $MAXH * $BW, $y + 15); Linea $g $GRIS .4 1 .88 }
  $barra = Caja $s ($BX + $d0 / $MAXH * $BW) ($y + 4) (($d1 - $d0) / $MAXH * $BW) 8 $col .5
  if ($i -eq $filas.Count) { $barra.Fill.Patterned(20); $barra.Fill.ForeColor.RGB = (RGBc $AEREO); $barra.Fill.BackColor.RGB = (RGBc (Mezcla $AEREO $BLANCO .45)) }
  [void](Texto $s $txtH ($BX + $BW + 6) ($y + 1) 52 14 'Oswald' 11 $(if ($i -eq $filas.Count) { $AEREO } else { $GRIS }) 3 0 -negrita)
}

# =====================================================================
# 2 y 3. ADAPTABILIDAD (4 pasos en dos diapositivas)
# =====================================================================
$N = 120
$ANG = @(0..($N - 1) | ForEach-Object { $_ / $N * [Math]::PI * 2 - [Math]::PI / 2 })
function RadioNec([double]$a, [double]$ph) { return 206 + 27 * [Math]::Sin(3 * $a + .6 + $ph * .9) + 17 * [Math]::Sin(5 * $a + 1.7 - $ph * 1.25) + 11 * [Math]::Sin(2 * $a + 2.4 + $ph * .7) }
function Mancha($s, [double]$cx, [double]$cy, [double]$k, [double]$ph) {
  $p = @(0..($N - 1) | ForEach-Object { $r = (RadioNec $ANG[$_] $ph) * $k; , @(($cx + $r * [Math]::Cos($ANG[$_])), ($cy + $r * [Math]::Sin($ANG[$_]))) })
  $m = { param($a, $b) , @((($a[0] + $b[0]) / 2), (($a[1] + $b[1]) / 2)) }
  $ini = & $m $p[$N - 1] $p[0]
  $fb = $s.Shapes.BuildFreeform(1, [single]$ini[0], [single]$ini[1])
  $prev = $ini
  for ($i = 0; $i -lt $N; $i++) {
    $c = $p[$i]; $fin = & $m $p[$i] $p[($i + 1) % $N]
    $fb.AddNodes(1, 1, [single]($prev[0] + 2 / 3 * ($c[0] - $prev[0])), [single]($prev[1] + 2 / 3 * ($c[1] - $prev[1])), [single]($fin[0] + 2 / 3 * ($c[0] - $fin[0])), [single]($fin[1] + 2 / 3 * ($c[1] - $fin[1])), [single]$fin[0], [single]$fin[1])
    $prev = $fin
  }
  return $fb.ConvertToShape()
}
function Borde([double]$cx, [double]$cy, [double]$k, [double]$grados, [double]$ph, [double]$extra = 0) {
  $a = $grados * $RAD; $r = (RadioNec $a $ph) * $k + $extra
  return @(($cx + $r * [Math]::Cos($a)), ($cy + $r * [Math]::Sin($a)))
}
function Pastilla($s, [string]$txt, [double]$cx, [double]$cy, [double]$tam = 8.5, [string]$fuente = 'Inter Medium', [string]$fondo = $BLANCO, [string]$color = $GRIS) {
  $w = [Math]::Max(46, $txt.Length * $tam * .52 + 16); $h = $tam + 10
  $sh = Caja $s ($cx - $w / 2) ($cy - $h / 2) $w $h $fondo .5
  Linea $sh '#E6D6C8' .6
  $tf = $sh.TextFrame; $tf.MarginLeft = 2; $tf.MarginRight = 2; $tf.MarginTop = 0; $tf.MarginBottom = 0; $tf.WordWrap = 0; $tf.AutoSize = 0
  $tf.TextRange.Text = $txt; $tf.TextRange.Font.Name = $fuente; $tf.TextRange.Font.Size = $tam; $tf.TextRange.Font.Color.RGB = (RGBc $color)
  $tf.TextRange.ParagraphFormat.Alignment = 2; $tf.VerticalAnchor = 3
  return $sh
}
function TextoCentro($s, [string]$txt, [double]$cx, [double]$cy, [double]$w, [double]$h, [string]$fuente, [double]$tam, [string]$color, [switch]$negrita) {
  $sh = Texto $s $txt ($cx - $w / 2) ($cy - $h / 2) $w $h $fuente $tam $color 2 0 -negrita:$negrita
  $sh.TextFrame.VerticalAnchor = 3; return $sh
}

function Cabecera($s, [string]$pagina) {
  Franjitas $s 48 36
  [void](Texto $s 'ADAPTABILIDAD' 72 35 200 12 'Inter SemiBold' 9.5 $ROJO 1 2.2)
  [void](Texto $s $A['antetitulo'] 48 54 460 26 'Inter Light' 19 $GRIS)
  $tit = ($A['titulo'] -replace '\*', '').ToUpperInvariant()
  $t = Texto $s $tit 48 78 520 52 'Oswald' 38 $GRIS 1 0 -negrita
  $i = $tit.IndexOf('FORD'); if ($i -ge 0) { $t.TextFrame.TextRange.Characters($i + 1, 4).Font.Color.RGB = (RGBc $ROJO) }
  [void](Texto $s $A['bajada'] 600 70 300 60 'Inter Light' 11 $GRIS 1 0 -abajo)
  [void](Texto $s $pagina 830 36 82 12 'Oswald' 9 '#9A9A9A' 3 1.5)
  Logo $s
}
function Tarjeta($s, [int]$n, [double]$l) {
  $p = $A['pasos'][$n - 1]
  $c = Caja $s $l 150 420 340 $BLANCO .05; $c.Adjustments.Item(1) = .05; Sombra $c 22 10 .86
  # número, título y texto
  [void](Texto $s ('{0:D2}' -f $n) ($l + 26) 372 40 30 'Oswald' 24 $ROJO 1 0 -negrita)
  [void](Texto $s ($p['titulo'].ToUpperInvariant()) ($l + 66) 376 330 26 'Oswald' 19 $GRIS 1 .5 -negrita)
  $txt = $p['texto']
  if ($n -eq 3) { $txt = 'Las herramientas de nuestro servicio **no son un producto de catálogo**: nuestro equipo las desarrolla y adapta para ustedes.' }
  [void](Texto $s $txt ($l + 26) 410 368 70 'Inter Light' 12.5 $GRIS)
  $raya = $s.Shapes.AddLine($l + 26, 365, $l + 394, 365); Linea $raya $GRIS .5 1 .85
}

# ---- Diapositiva 2: pasos 1 y 2 ----
$s = NuevaDiapositiva
Cabecera $s '1 / 2'
Tarjeta $s 1 48; Tarjeta $s 2 492
# Paso 1: la necesidad de Ford y sus etiquetas alrededor
$cx = 258; $cy = 256; $k = .3
$m = Mancha $s $cx $cy $k 0; Relleno $m $ROJO .9; Linea $m $ROJO 1.5 4
$etiq = $A['pasos'][0]['etiquetas']; $angs = @(-150, -96, -38, 18, 82, 146, 200, 250)
for ($i = 0; $i -lt $etiq.Count; $i++) {
  $g = $angs[$i]; $b = Borde $cx $cy $k $g 0 3
  $ex = $cx + 150 * [Math]::Cos($g * $RAD); $ey = $cy + 82 * [Math]::Sin($g * $RAD)
  $ln = $s.Shapes.AddLine($b[0], $b[1], $ex, $ey); Linea $ln $ROJO .75 1 .45
  $dot = Circulo $s $b[0] $b[1] 4 $ROJO
  [void](Pastilla $s $etiq[$i] $ex $ey 8.5)
}
[void](TextoCentro $s ($A['necesidad'] -replace ' de ', "`nde ") $cx $cy 110 40 'Oswald' 13 $GRIS -negrita)
# Paso 2: la solución estándar no encaja; la de CARGO toma la forma exacta
$cx = 702; $cy = 252
$cuad = $s.Shapes.AddShape(1, $cx - 150, $cy - 44, 88, 88); Relleno $cuad '#E9E5E0'; Linea $cuad '#9A9894' 1; $cuad.Rotation = 14
foreach ($r in 45, -45) { $x = $s.Shapes.AddLine($cx - 128, $cy - 22, $cx - 84, $cy + 22); Linea $x $ROJO 4; $x.Rotation = $(if ($r -lt 0) { 90 } else { 0 }) }
[void](TextoCentro $s $A['estandar'] ($cx - 106) ($cy + 70) 140 14 'Oswald' 11.5 $GRIS -negrita)
[void](TextoCentro $s $A['estandarNota'] ($cx - 106) ($cy + 84) 140 12 'Inter Light' 9 '#7A7A7A')
$fl = $s.Shapes.AddLine($cx - 42, $cy, $cx + 2, $cy); Linea $fl $GRIS 1.2 1 .4; $fl.Line.EndArrowheadStyle = 2
$k2 = .27
$m = Mancha $s ($cx + 92) $cy ($k2 * 1.08) 0; SinRelleno $m; Linea $m $ROJO 1.2 4
$m = Mancha $s ($cx + 92) $cy $k2 0; Relleno $m $ROJO; SinLinea $m; Sombra $m 16 6 .75 $ROJO
[void](TextoCentro $s $A['medida'] ($cx + 92) ($cy - 8) 110 16 'Oswald' 13 $BLANCO -negrita)
[void](TextoCentro $s $A['medidaNota'] ($cx + 92) ($cy + 9) 110 12 'Inter Light' 9 $BLANCO)

# ---- Diapositiva 3: pasos 3 y 4 ----
$s = NuevaDiapositiva
Cabecera $s '2 / 2'
Tarjeta $s 3 48; Tarjeta $s 4 492
# Paso 3: la solución en el centro y los sistemas desarrollados para Ford alrededor
$cx = 258; $cy = 256; $k = .25
$sist = $A['pasos'][2]['sistemas']; $nS = $sist.Count
for ($i = 0; $i -lt $nS; $i++) {
  $g = -78 + ($i + .5) * 360 / $nS; $b = Borde $cx $cy $k $g 0 2
  $ex = $cx + 150 * [Math]::Cos($g * $RAD); $ey = $cy + 84 * [Math]::Sin($g * $RAD)
  $ln = $s.Shapes.AddLine($b[0], $b[1], $ex, $ey); Linea $ln $ROJO .75 1 .5
}
$m = Mancha $s $cx $cy $k 0; Relleno $m $ROJO; SinLinea $m; Sombra $m 16 6 .75 $ROJO
[void](TextoCentro $s ($A['sello'] -replace ' para ', "`npara ") $cx $cy 100 34 'Oswald' 12 $BLANCO -negrita)
for ($i = 0; $i -lt $nS; $i++) {
  $g = -78 + ($i + .5) * 360 / $nS
  $ex = $cx + 150 * [Math]::Cos($g * $RAD); $ey = $cy + 84 * [Math]::Sin($g * $RAD)
  # ficha de dos renglones: el sistema y "A MEDIDA" en rojo
  $pa = Pastilla $s ($sist[$i] + "`r" + $A['aMedida'].ToUpperInvariant()) $ex $ey 8.5 'Inter SemiBold'
  $w = [Math]::Max(46, $sist[$i].Length * 8.5 * .52 + 16); $pa.Width = $w; $pa.Left = $ex - $w / 2; $pa.Height = 27; $pa.Top = $ey - 13.5
  $r2 = $pa.TextFrame.TextRange.Paragraphs(2); $r2.Font.Size = 6; $r2.Font.Color.RGB = (RGBc $ROJO); $pa.TextFrame2.TextRange.Paragraphs(2).Font.Spacing = 1
  $pa.TextFrame.TextRange.ParagraphFormat.SpaceWithin = .9
}
# Paso 4: la necesidad cambia y la solución la sigue (medimos, ajustamos, mejoramos)
$cx = 702; $cy = 262; $k = .25
$m = Mancha $s ($cx + 4) ($cy - 2) $k 1.9; SinRelleno $m; Linea $m $ROJO 1.3 4
$m = Mancha $s $cx $cy ($k * .96) 1.2; Relleno $m $ROJO .12; SinLinea $m; Sombra $m 16 6 .75 $ROJO
[void](TextoCentro $s "La solución`nse adapta" $cx $cy 100 34 'Oswald' 12 $BLANCO -negrita)
# ciclo con flechas
$R = 96
foreach ($tramo in @(@(-135, -45), @(-5, 95), @(135, 195))) {
  $pts = @(); $a0 = $tramo[0] * $RAD; $a1 = $tramo[1] * $RAD
  # arco como Bézier cúbica (aprox.) en dos mitades
  $mid = ($a0 + $a1) / 2
  foreach ($seg in @(@($a0, $mid), @($mid, $a1))) {
    $s0 = $seg[0]; $s1 = $seg[1]; $kk = 4 / 3 * [Math]::Tan(($s1 - $s0) / 4)
    $P0 = @(($cx + $R * [Math]::Cos($s0)), ($cy + $R * .78 * [Math]::Sin($s0))); $P3 = @(($cx + $R * [Math]::Cos($s1)), ($cy + $R * .78 * [Math]::Sin($s1)))
    $C1 = @(($P0[0] - $kk * $R * [Math]::Sin($s0)), ($P0[1] + $kk * $R * .78 * [Math]::Cos($s0))); $C2 = @(($P3[0] + $kk * $R * [Math]::Sin($s1)), ($P3[1] - $kk * $R * .78 * [Math]::Cos($s1)))
    if (-not $pts.Count) { $pts += , $P0 }
    $pts += , $C1; $pts += , $C2; $pts += , $P3
  }
  $arc = $s.Shapes.AddCurve((Puntos $pts)); SinRelleno $arc; Linea $arc $GRIS 1.3 1 .35; $arc.Line.EndArrowheadStyle = 2
}
# las etiquetas, en los huecos entre las flechas
$etq = @(@('Medimos', -25), @('Ajustamos', 115), @('Mejoramos', 210))
foreach ($e in $etq) {
  $g = $e[1] * $RAD; $ex = $cx + ($R + 24) * [Math]::Cos($g); $ey = $cy + ($R * .78 + 12) * [Math]::Sin($g)
  [void](Pastilla $s $e[0] $ex $ey 9 'Oswald Medium' $CREMA $ROJO)
}

# ---------- Guardar ----------
if (Test-Path $Salida) { Remove-Item $Salida -Force }
try { $pres.SaveAs($Salida, 24, -1) } catch { $pres.SaveAs($Salida, 24) }
if ($Capturas) {
  New-Item -ItemType Directory -Force $Capturas | Out-Null
  for ($i = 1; $i -le $pres.Slides.Count; $i++) { $pres.Slides.Item($i).Export((Join-Path $Capturas "diapo$i.png"), 'PNG', 1920, 1080) }
}
$pres.Close()
$pp.Quit()
'Listo: ' + $Salida
