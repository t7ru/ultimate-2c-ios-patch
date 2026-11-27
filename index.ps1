param(
	[Parameter(Mandatory = $true, Position = 0)]
	[string]$InputPath,
	[Parameter(Mandatory = $true, Position = 1)]
	[string]$OutputPath
)

$ErrorActionPreference = 'Stop'

$OUTER = 28
$SIZE_OFF = 0x18

# IEEE 802.3 CRC-32
$crcTable = [uint32[]]::new(256)
for ($i = 0; $i -lt 256; $i++)
{
	$c = [uint32]$i
	for ($k = 0; $k -lt 8; $k++)
	{
		$c = if ($c -band 1)
		{ 0xEDB88320 -bxor ($c -shr 1)
		} else
		{ $c -shr 1
		}
	}
	$crcTable[$i] = $c
}

function Get-Crc32([byte[]]$Data, [int]$Offset, [int]$Length)
{
	$crc = [uint32]::MaxValue
	for ($i = $Offset; $i -lt ($Offset + $Length); $i++)
	{
		$crc = $crcTable[($crc -bxor $Data[$i]) -band 0xFF] -bxor ($crc -shr 8)
	}
	return ($crc -bxor [uint32]::MaxValue)
}

$resolvedIn = (Resolve-Path -LiteralPath $InputPath).Path
$raw = [System.IO.File]::ReadAllBytes($resolvedIn)

if ($raw.Length -lt ($OUTER + 0x20))
{ throw "file too small"
}

$imageSize = [uint32](
	([int]$raw[$OUTER + $SIZE_OFF]) -bor
	(([int]$raw[$OUTER + $SIZE_OFF + 1]) -shl 8) -bor
	(([int]$raw[$OUTER + $SIZE_OFF + 2]) -shl 16) -bor
	(([int]$raw[$OUTER + $SIZE_OFF + 3]) -shl 24)
)
if (($OUTER + $imageSize) -gt $raw.Length)
{ throw "image_size exceeds file"
}

$magic = [System.Text.Encoding]::ASCII.GetString($raw, $OUTER + 8, 5)
if ($magic -ne "KNLTP")
{ throw "not a 2C pad image (magic '$magic')"
}

$hits = [System.Collections.Generic.List[int]]::new()
$end = $OUTER + [int]$imageSize - 3
for ($i = $OUTER; $i -le $end; $i++)
{
	if ($raw[$i] -eq 0x02 -and $raw[$i + 1] -eq 0xC8 -and $raw[$i + 2] -eq 0x2D)
	{
		$hits.Add($i)
	}
}
if ($hits.Count -ne 1)
{
	throw "expected one PnP ID (02 c8 2d), found $($hits.Count)"
}

$pidOff = $hits[0] + 3
$relOff = $pidOff - $OUTER
$pidVal = [uint16](([int]$raw[$pidOff]) -bor (([int]$raw[$pidOff + 1]) -shl 8))

if ($pidVal -eq 0x6002)
{
	Write-Host ("already iOS PID 0x6002 @ 0x{0:x}" -f $relOff)
} elseif ($pidVal -eq 0x301B)
{
	$raw[$pidOff] = 0x02
	$raw[$pidOff + 1] = 0x60
	Write-Host ("patched PID 0x301B -> 0x6002 @ 0x{0:x}" -f $relOff)
} else
{
	throw ("unexpected PID @ 0x{0:x}: 0x{1:x4}" -f $relOff, $pidVal)
}

$bodyLen = [int]$imageSize - 4
$crcOff = $OUTER + $bodyLen
$patchedCrc = (Get-Crc32 $raw $OUTER $bodyLen) -bxor [uint32]::MaxValue

$raw[$crcOff]     = [byte]($patchedCrc -band 0xFF)
$raw[$crcOff + 1] = [byte](($patchedCrc -shr 8) -band 0xFF)
$raw[$crcOff + 2] = [byte](($patchedCrc -shr 16) -band 0xFF)
$raw[$crcOff + 3] = [byte](($patchedCrc -shr 24) -band 0xFF)

if ((Get-Crc32 $raw $OUTER ([int]$imageSize)) -ne [uint32]::MaxValue)
{
	throw "image CRC residual is not 0xffffffff"
}

$resolvedOut = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
[System.IO.File]::WriteAllBytes($resolvedOut, $raw)
Write-Host "wrote $resolvedOut ($($raw.Length) bytes)"
