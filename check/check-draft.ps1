# CAKE Voice Linter: the Windows checker. Started by check-draft.cmd.
# Written for Windows PowerShell 5.1, which ships with Windows, so there is nothing to install but Vale.
# The Mac version is check-draft.jxa. When you change one, change the other the same way.
#
# What it does, in order:
#   1. Reads the draft (.docx, .md, .txt) into memory.
#   2. Turns a Word file into Markdown, so headings stay headings and list items stay list items.
#   3. Sends that text to Vale through a pipe. No copy of the draft is written to disk.
#   4. Writes one report next to the draft and opens it.
#
# Keep this file in plain ASCII. PowerShell 5.1 misreads anything else unless the file carries a mark.

param(
    [switch]$NoOpen,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Files
)

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$dropped = [bool]$env:CAKE_DROPPED

function Close-Window([int]$code) {
    if ($dropped) { Write-Host ''; [void](Read-Host 'Press Enter to close this window') }
    exit $code
}

if ($ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') {
    Write-Host ''
    Write-Host 'Your company limits what PowerShell can do on this computer, so this tool cannot run here.'
    Write-Host 'Show your IT team this folder, or use the steps for a text file in ROLLOUT.md.'
    Close-Window 2
}

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.Web.Extensions

$marker = 'cake-voice-linter-report'
$kit = 'https://www.surefirepanel.com/voice-kit'
$lq = [string][char]0x201C; $rq = [string][char]0x201D
$inv = [System.Globalization.CultureInfo]::InvariantCulture
$ordinal = [System.StringComparer]::Ordinal
$letterCase = [System.StringComparison]::OrdinalIgnoreCase

# Names a writer can read, in place of the rule file names.
$names = @{
    'AITells.Acronyms' = 'Acronyms not spelled out'
    'AITells.BoldLabelBullets' = 'Bullets that start with a label'
    'AITells.ChatLeftovers' = 'Text left over from a chat window'
    'AITells.ClaimWithoutProof' = 'Claims with no proof nearby'
    'AITells.ClosingLine' = 'Closing lines that only sum up'
    'AITells.ClosingSummary' = 'Closing sections that repeat'
    'AITells.ColonHeadlines' = 'Two-part headings with a colon'
    'AITells.DramaticFragments' = 'Dramatic fragments'
    'AITells.EmDash' = 'Dashes used as punctuation'
    'AITells.EvenParagraphs' = 'Paragraphs all the same length'
    'AITells.Exclamations' = 'Too many exclamation points'
    'AITells.Hedging' = 'Hedges'
    'AITells.NotXButY' = "${lq}Not this, but that${rq}"
    'AITells.NothingToCheck' = "Paragraphs with no fact to check"
    'AITells.ParticipialTails' = "Sentences that end in an ${lq}-ing${rq} tail"
    'AITells.PastedFormatting' = 'Leftover chat formatting'
    'AITells.Phrases' = 'Stock phrases'
    'AITells.ReadabilityGrade' = 'Reading level'
    'AITells.RepeatedOpenings' = 'Sentences that start the same way'
    'AITells.RhetoricalQuestions' = 'Rhetorical questions'
    'AITells.SentenceLength' = 'Long sentences'
    'AITells.Signposting' = 'Announcing the point'
    'AITells.Tells2026' = 'Newer AI habits'
    'AITells.Transitions' = 'Connectors'
    'AITells.Triplets' = 'Lists of three'
    'AITells.UniformSentences' = 'Sentences all the same length'
    'AITells.VagueAttribution' = 'Sources with no name'
    'AITells.Vocabulary' = 'Overused words'
    'Punctuation.ColonPlacement' = 'Colons in the wrong place'
    'Punctuation.CommaAfterYear' = 'Comma after the year'
    'Punctuation.CommaBeforeBut' = "Comma before ${lq}but${rq}"
    'Punctuation.CommaSplice' = 'Two sentences joined by a comma'
    'Punctuation.SerialComma' = "Comma before the last ${lq}and${rq}"
    'Punctuation.Spacing' = 'Spacing around commas and colons'
    'Vale.Spelling' = 'Spelling and names'
    'Vale.Terms' = 'Names typed the wrong way'
    'Vale.Avoid' = 'Banned words'
    'Vale.Repetition' = 'Repeated words'
}
$levels = @{ 'error' = 'Fix'; 'warning' = 'Check'; 'suggestion' = 'Consider' }
$rank = @{ 'error' = 0; 'warning' = 1; 'suggestion' = 2 }
# These fire on every use of the same word, so the report shows the first one and a count.
$once = @('AITells.Acronyms', 'Vale.Spelling', 'Vale.Terms')

# A problem the writer can act on. Anything else is a fault in the tool.
function Stop-Check([string]$message) { throw (New-Object System.ApplicationException $message) }

function Find-Vale {
    $found = Get-Command 'vale.exe' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.Path }
    $places = @(
        (Join-Path $here 'vale.exe'), (Join-Path $root 'vale.exe'),
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links\vale.exe",
        "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\errata-ai.Vale*\vale.exe",
        "$env:ProgramFiles\WinGet\Links\vale.exe",
        "$env:USERPROFILE\scoop\shims\vale.exe", "$env:ProgramData\chocolatey\bin\vale.exe")
    foreach ($place in $places) {
        $hit = Get-ChildItem -Path ($place -replace '([\[\]])', '`$1') -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    return $null
}

function Select-Drafts {
    Add-Type -AssemblyName System.Windows.Forms
    $box = New-Object System.Windows.Forms.OpenFileDialog
    $box.Title = 'Pick the draft to check'
    $box.Filter = 'Drafts (*.docx;*.docm;*.md;*.txt)|*.docx;*.docm;*.md;*.txt|All files (*.*)|*.*'
    $box.Multiselect = $true
    # An owner that stays on top keeps the picker from opening behind other windows.
    $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
    if ($box.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK) { return $box.FileNames }
}

# ---------- reading files ----------

function Read-Bytes([string]$path) {
    # Asks for shared access, so a draft that is open in Word can still be read.
    $stream = New-Object System.IO.FileStream($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, ([System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete))
    try {
        $memory = New-Object System.IO.MemoryStream
        $stream.CopyTo($memory)
        return , $memory.ToArray()
    } finally { $stream.Dispose() }
}

function ConvertTo-Text([byte[]]$bytes) {
    $text = $null
    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) { $text = [System.Text.Encoding]::Unicode.GetString($bytes) }
    elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF) { $text = [System.Text.Encoding]::BigEndianUnicode.GetString($bytes) }
    else {
        try { $text = (New-Object System.Text.UTF8Encoding($false, $true)).GetString($bytes) }
        catch { $text = [System.Text.Encoding]::GetEncoding(1252).GetString($bytes) } # Word's default Plain Text
    }
    return $text.TrimStart([char]0xFEFF).Replace("`r`n", "`n").Replace("`r", "`n")
}

function Measure-Words([string]$s) { return [regex]::Matches($s, '\S*[A-Za-z0-9]\S*').Count }
function Clear-Space([string]$s) { return [regex]::Replace($s, '[\s\u00A0]+', ' ').Trim() }

# The text after a typed bullet, or nothing when the line does not start with one.
function Get-Bullet([string]$s) {
    $m = [regex]::Match($s, '^(?:[\u2022\u00B7\u25AA\u25CF\u25E6\u2023\uF0B7]\s*|[-*+o\u2013]\s+(?=\S))(\S.*)$')
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# Keeps Markdown from reading a character in the draft as formatting.
function Protect-Text([string]$s) {
    $s = [regex]::Replace($s, '([\\*`~<])', '\$1')
    return [regex]::Replace($s, '^([#>=+|-])', '\$1')
}
function Get-Plain([string]$s) {
    $s = [regex]::Replace($s, '\[([^\]]*)\]\(<?([^)>]*)>?\)', '$1 ($2)')
    $s = [regex]::Replace($s, '(?<!\\)\*\*', '')
    return [regex]::Replace($s, '\\([\\*`~<#>=+|.)-])', '$1')
}

# Collects paragraphs as Markdown, one per line, and remembers where each one came from.
function New-Draft {
    return @{ lines = (New-Object 'System.Collections.Generic.List[string]'); place = (New-Object 'System.Collections.Generic.List[string]'); words = 0; last = ''; head = '' }
}
function Add-Paragraph($doc, [string]$kind, [string]$md, [string]$where) {
    if (-not $md) { return }
    if ($doc.lines.Count -and -not ($kind -eq 'li' -and $doc.last -eq 'li')) { $doc.lines.Add(''); $doc.place.Add('') }
    if ($kind -eq 'li') { $doc.lines.Add('- ' + $md) }
    elseif ($kind -eq 'p') { $doc.lines.Add($md) }
    else { $doc.lines.Add(('#' * [int]$kind) + ' ' + $md) }
    $doc.place.Add($where)
    $doc.words += Measure-Words (Get-Plain $md)
    $doc.last = $kind
}

function Read-Markdown([string]$text) {
    $doc = New-Draft
    $head = ''
    foreach ($line in $text.Split("`n")) {
        $m = [regex]::Match($line, '^#{1,6}\s+(.*?)\s*#*$')
        $doc.lines.Add($line)
        if ($m.Success) { $head = Get-Plain $m.Groups[1].Value; $doc.place.Add('Heading') } else { $doc.place.Add($head) }
    }
    $doc.words = Measure-Words (Get-Plain $text)
    return $doc
}

# Plain text. Word writes each paragraph as one long line with no blank line between, and Markdown
# would run those together, so unless the file is wrapped by hand every line becomes a paragraph.
function Read-PlainText([string]$text) {
    $doc = New-Draft
    $raw = @($text.Split("`n") | ForEach-Object { Clear-Space $_ })
    $blank = $false; $long = $false
    foreach ($line in $raw) { if (-not $line) { $blank = $true } elseif ($line.Length -gt 120) { $long = $true } }
    $wrapped = $blank -and -not $long
    $hold = New-Object 'System.Collections.Generic.List[string]'
    foreach ($line in ($raw + @(''))) {
        $typed = Get-Bullet $line
        if ((-not $line -or $null -ne $typed) -and $hold.Count) { Add-Paragraph $doc 'p' (Protect-Text ($hold -join ' ')) ''; $hold.Clear() }
        if (-not $line) { continue }
        if ($null -ne $typed) { Add-Paragraph $doc 'li' (Protect-Text $typed) '' }
        elseif ($wrapped) { $hold.Add($line) }
        else { Add-Paragraph $doc 'p' (Protect-Text $line) '' }
    }
    return $doc
}

# ---------- Word ----------

# Opens one part of the .docx (a zip file) in memory. Nothing is unpacked to disk.
function Open-Part($zip, [string]$name) {
    if (-not $name) { return $null }
    $entry = $zip.GetEntry($name)
    if (-not $entry) { return $null }
    $settings = New-Object System.Xml.XmlReaderSettings
    $settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
    $settings.XmlResolver = $null
    $settings.CloseInput = $true
    return [System.Xml.XmlReader]::Create($entry.Open(), $settings)
}

function Read-Rels($zip, [string]$name) {
    $rels = @{}
    $r = Open-Part $zip $name
    if (-not $r) { return $rels }
    try {
        while ($r.Read()) {
            if ($r.NodeType -eq 'Element' -and $r.LocalName -eq 'Relationship') {
                $rels[$r.GetAttribute('Id')] = @{ type = ([string]$r.GetAttribute('Type')).Split('/')[-1]; target = [string]$r.GetAttribute('Target') }
            }
        }
    } finally { $r.Dispose() }
    return $rels
}
function Get-Target($rels, [string]$type, [string]$base) {
    foreach ($rel in $rels.Values) {
        if ($rel.type -eq $type) {
            if ($rel.target.StartsWith('/')) { return $rel.target.Substring(1) }
            return $base + $rel.target
        }
    }
    return ''
}

function Test-On($value) { return ([string]$value) -notmatch '^(0|false|off|none)$' }

function Read-Styles($zip, [string]$name) {
    $styles = New-Object System.Collections.Hashtable $ordinal
    $r = Open-Part $zip $name
    if (-not $r) { return $styles }
    $s = $null
    try {
        while ($r.Read()) {
            if ($r.NodeType -eq 'EndElement') { if ($r.Name -eq 'w:style') { $s = $null }; continue }
            if ($r.NodeType -ne 'Element') { continue }
            $n = $r.Name
            if ($n -eq 'w:style') {
                $s = @{ name = ''; based = ''; level = $null; list = $null; bold = $null; known = $null }
                $styles[[string]$r.GetAttribute('w:styleId')] = $s
            }
            elseif ($null -eq $s) { continue }
            elseif ($n -eq 'w:name') { $s.name = [string]$r.GetAttribute('w:val') }
            elseif ($n -eq 'w:basedOn') { $s.based = [string]$r.GetAttribute('w:val') }
            elseif ($n -eq 'w:outlineLvl') { $s.level = [int]$r.GetAttribute('w:val') }
            elseif ($n -eq 'w:numId') { $s.list = ($r.GetAttribute('w:val') -ne '0') }
            elseif ($n -eq 'w:b') { $s.bold = Test-On $r.GetAttribute('w:val') }
        }
    } finally { $r.Dispose() }
    return $styles
}
function Get-Inherited($styles, [string]$id, [string]$key) {
    $c = $styles[$id]
    for ($i = 0; $c -and $i -lt 20; $i++) {
        if ($null -ne $c[$key]) { return $c[$key] }
        $c = $styles[$c.based]
    }
    return $null
}
function Get-Style($styles, [string]$id) {
    if ($styles[$id] -and $styles[$id].known) { return $styles[$id].known }
    $name = $id
    if ($styles[$id] -and $styles[$id].name) { $name = $styles[$id].name }
    $name = $name.ToLowerInvariant()
    $level = $null
    if ($name -match '^heading ?(\d)') { $level = [Math]::Min([int]$Matches[1], 6) }
    elseif ($name -match '^(title|subtitle)$') { $level = 1 }
    else {
        $outline = Get-Inherited $styles $id 'level'
        if ($null -ne $outline -and $outline -lt 9) { $level = [Math]::Min($outline + 1, 6) }
    }
    $known = @{
        level = $level
        list = [bool]((Get-Inherited $styles $id 'list') -or ($name -match '^list (bullet|number)'))
        bold = [bool](Get-Inherited $styles $id 'bold')
        skip = ($name -match '^(toc|table of figures|index)( |\d|$)')
    }
    if ($styles[$id]) { $styles[$id].known = $known }
    return $known
}

# Left out: deleted and moved-from text, old formatting, field codes, and the second copy Word
# keeps of every text box.
$skipped = New-Object 'System.Collections.Generic.HashSet[string]'
foreach ($n in @('w:del', 'w:moveFrom', 'mc:Fallback', 'w:instrText', 'w:delText', 'w:delInstrText', 'w:pPrChange', 'w:rPrChange', 'w:tblPrChange',
        'w:trPrChange', 'w:tcPrChange', 'w:sectPrChange', 'w:sectPr', 'w:tabs', 'w:tblPr', 'w:tcPr', 'w:rubyPr', 'w:rt')) { [void]$skipped.Add($n) }

function Read-Word([byte[]]$bytes) {
    if (-not $bytes.Length) { Stop-Check 'There is no text in this file to check. The file is empty.' }
    if ($bytes.Length -ge 4 -and $bytes[0] -eq 0xD0 -and $bytes[1] -eq 0xCF -and $bytes[2] -eq 0x11 -and $bytes[3] -eq 0xE0) {
        Stop-Check 'This Word file is locked, by a password or a sensitivity label, so the text cannot be read. Ask whoever set the lock how to work with it. Do not remove a CUI label just to run this check.'
    }
    $damaged = 'This does not look like a Word document, or it is damaged. Open it in Word, save it again as .docx, and try once more.'
    $zip = $null
    try { $zip = New-Object System.IO.Compression.ZipArchive((New-Object System.IO.MemoryStream(, $bytes)), [System.IO.Compression.ZipArchiveMode]::Read) }
    catch { Stop-Check $damaged }
    try {
        $main = Get-Target (Read-Rels $zip '_rels/.rels') 'officeDocument' ''
        if (-not $main) { $main = 'word/document.xml' }
        if (-not $zip.GetEntry($main)) { Stop-Check $damaged }
        $base = $main -replace '[^/]*$', ''
        $rels = Read-Rels $zip ($base + '_rels/' + $main.Split('/')[-1] + '.rels')
        $styles = Read-Styles $zip (Get-Target $rels 'styles' $base)
        $doc = New-Draft
        Read-Body $zip $main $doc $styles $rels ''
        foreach ($kind in @(@('footnotes', 'Footnote'), @('endnotes', 'Endnote'))) {
            $at = Get-Target $rels $kind[0] $base
            if ($at) { Read-Body $zip $at $doc $styles (Read-Rels $zip ($base + '_rels/' + $at.Split('/')[-1] + '.rels')) $kind[1] }
        }
        return $doc
    } finally { $zip.Dispose() }
}

# Turns one finished Word paragraph into a line of Markdown.
function Add-WordParagraph($doc, $styles, $q, $runs, [int]$tables, [string]$note, [int]$noteNo) {
    $st = Get-Style $styles $q.style
    if ($st.skip) { return }
    $all = New-Object System.Text.StringBuilder
    $allBold = $true
    foreach ($run in $runs) {
        [void]$all.Append($run.t)
        if ($allBold -and $run.t.Trim()) { if ($null -ne $run.b) { $allBold = $run.b } else { $allBold = $st.bold } }
    }
    $text = Clear-Space $all.ToString()
    if (-not $text) { return }
    $level = $st.level
    if ($null -ne $q.level) { if ($q.level -lt 9) { $level = [Math]::Min($q.level + 1, 6) } else { $level = $null } }
    $list = $st.list
    if ($null -ne $q.list) { $list = $q.list }
    # Many writers bold a line instead of using a heading style. A short bold line counts as one.
    if ($null -eq $level -and -not $list -and -not $tables -and -not $note -and $allBold -and (Measure-Words $text) -le 12 -and $text -notmatch '[.!?:;,]$') { $level = 3 }
    if ($null -ne $level -and -not $tables -and -not $note) {
        $doc.head = $text
        Add-Paragraph $doc ([string]$level) (Protect-Text $text) 'Heading'
        return
    }
    $where = $doc.head
    if ($note) { $where = "$note $noteNo" }
    elseif ($tables) { $where = 'Table'; if ($doc.head) { $where += ', under ' + $doc.head } }
    $typed = $null
    if (-not $list) { $typed = Get-Bullet $text }
    if ($null -ne $typed) { $list = $true }
    $md = ''
    if ($list -and -not $allBold -and $null -eq $typed) {
        # Keep a bold opening bold, so "Label." bullets are caught.
        $lead = ''; $i = 0
        while ($i -lt $runs.Count -and (-not $runs[$i].t.Trim() -or $runs[$i].b)) { $lead += $runs[$i].t; $i++ }
        $tail = 'x'
        for (; $i -lt $runs.Count; $i++) { $tail += $runs[$i].t }
        $rest = (Clear-Space $tail).Substring(1)
        if ((Clear-Space $lead) -and $rest) {
            $gap = ''
            if ($lead -match '\s$' -and $rest -notmatch '^\s') { $gap = ' ' }
            $md = '**' + (Protect-Text (Clear-Space $lead)) + '**' + $gap + [regex]::Replace($rest, '([\\*`~<])', '\$1')
        }
    }
    if (-not $md) { if ($null -ne $typed) { $md = Protect-Text $typed } else { $md = Protect-Text $text } }
    foreach ($link in $q.links) { $md += " [link](<$link>)" }
    $kind = 'p'
    if ($list) { $kind = 'li' }
    Add-Paragraph $doc $kind $md $where
}

function Read-Body($zip, [string]$name, $doc, $styles, $rels, [string]$note) {
    $r = Open-Part $zip $name
    if (-not $r) { return }
    $paras = New-Object System.Collections.Stack   # more than one when a text box sits inside a paragraph
    $rows = New-Object System.Collections.Stack
    $p = $null; $skip = 0; $tables = 0; $depth = 0; $dropRow = -1; $noteNo = 0
    $carry = $null; $carryDepth = 0                # text of a paragraph whose paragraph mark was deleted
    try {
        while ($r.Read()) {
            $type = $r.NodeType
            if ($type -eq [System.Xml.XmlNodeType]::Element) {
                $n = $r.Name; $empty = $r.IsEmptyElement
                if (-not $empty) { $depth++ }
                if ($skip) { if (-not $empty) { $skip++ }; continue }
                if ($dropRow -ge 0) { continue }
                if ($skipped.Contains($n)) {
                    if ($n -eq 'w:del') {
                        if ($p -and $p.inPr) { $p.markDeleted = $true }
                        elseif ($rows.Count -and $rows.Peek().inPr) { $dropRow = $rows.Peek().depth }
                    }
                    if (-not $empty) { $skip = 1 }
                    continue
                }
                if ($n -eq 'w:p') {
                    if ($empty) { continue }
                    $p = @{ style = ''; level = $null; list = $null; runs = (New-Object 'System.Collections.Generic.List[object]'); links = @(); markDeleted = $false; inPr = $false; inRun = $false; inT = $false; bold = $null; hidden = $false }
                    $paras.Push($p)
                }
                elseif ($n -eq 'w:tbl') { if (-not $empty) { $tables++ } }
                elseif ($n -eq 'w:tr') { if (-not $empty) { $rows.Push(@{ depth = $depth; inPr = $false }) } }
                elseif ($n -eq 'w:trPr') { if (-not $empty -and $rows.Count) { $rows.Peek().inPr = $true } }
                elseif ($n -eq 'w:footnote' -or $n -eq 'w:endnote') {
                    $noteType = $r.GetAttribute('w:type')
                    if ($noteType -and $noteType -ne 'normal') { if (-not $empty) { $skip = 1 } } else { $noteNo++ }
                }
                elseif ($null -eq $p) { continue }
                elseif ($n -eq 'w:hyperlink') {
                    # Only links that carry a chat tool's tag matter to the rules.
                    $id = $r.GetAttribute('r:id')
                    if ($id -and $rels[$id] -and $rels[$id].target -match 'utm_source') { $p.links += ($rels[$id].target -replace '[<>\s]', '') }
                }
                elseif ($n -eq 'w:pPr') { $p.inPr = -not $empty }
                elseif ($n -eq 'w:pStyle') { $p.style = [string]$r.GetAttribute('w:val') }
                elseif ($n -eq 'w:outlineLvl') { $p.level = [int]$r.GetAttribute('w:val') }
                elseif ($n -eq 'w:numId') { $p.list = ($r.GetAttribute('w:val') -ne '0') }
                elseif ($n -eq 'w:r') { $p.inRun = -not $empty; $p.bold = $null; $p.hidden = $false }
                elseif (-not $p.inRun) { continue }
                elseif ($n -eq 'w:t') { $p.inT = -not $empty }
                elseif ($n -eq 'w:b') { $p.bold = Test-On $r.GetAttribute('w:val') }
                elseif ($n -eq 'w:rStyle') { if ($null -eq $p.bold -and $r.GetAttribute('w:val') -match 'strong') { $p.bold = $true } }
                elseif ($n -eq 'w:vanish') { $p.hidden = Test-On $r.GetAttribute('w:val') }
                elseif ($n -eq 'w:tab' -or $n -eq 'w:br' -or $n -eq 'w:cr') { $p.runs.Add(@{ t = ' '; b = $p.bold }) }
                elseif ($n -eq 'w:noBreakHyphen') { $p.runs.Add(@{ t = '-'; b = $p.bold }) }
            }
            elseif ($type -eq [System.Xml.XmlNodeType]::EndElement) {
                $n = $r.Name
                $depth--
                if ($skip) { $skip--; continue }
                if ($dropRow -ge 0) { if ($n -eq 'w:tr' -and $depth -eq $dropRow - 1) { $dropRow = -1; [void]$rows.Pop() }; continue }
                if ($n -eq 'w:tbl') { $tables-- }
                elseif ($n -eq 'w:tr') { [void]$rows.Pop() }
                elseif ($n -eq 'w:trPr') { if ($rows.Count) { $rows.Peek().inPr = $false } }
                elseif ($null -eq $p) { continue }
                elseif ($n -eq 'w:t') { $p.inT = $false }
                elseif ($n -eq 'w:r') { $p.inRun = $false }
                elseif ($n -eq 'w:pPr') { $p.inPr = $false }
                elseif ($n -eq 'w:p') {
                    $runs = $p.runs
                    if ($null -ne $carry -and $carryDepth -eq $paras.Count) { $carry.AddRange($runs); $runs = $carry; $carry = $null }
                    if ($p.markDeleted) { $carry = $runs; $carryDepth = $paras.Count }
                    else { Add-WordParagraph $doc $styles $p $runs $tables $note $noteNo }
                    [void]$paras.Pop()
                    if ($paras.Count) { $p = $paras.Peek() } else { $p = $null }
                }
            }
            elseif ($p -and $p.inT -and -not $skip -and $dropRow -lt 0 -and -not $p.hidden) {
                if ($type -eq [System.Xml.XmlNodeType]::Text -or $type -eq [System.Xml.XmlNodeType]::SignificantWhitespace -or $type -eq [System.Xml.XmlNodeType]::Whitespace -or $type -eq [System.Xml.XmlNodeType]::CDATA) {
                    $p.runs.Add(@{ t = $r.Value; b = $p.bold })
                }
            }
        }
        if ($null -ne $carry) { Add-WordParagraph $doc $styles @{ style = ''; level = $null; list = $null; links = @() } $carry 0 $note $noteNo }
    } finally { $r.Dispose() }
}

# ---------- Vale ----------

function Invoke-Vale([string]$text, [string]$vale, [string]$config) {
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $start = New-Object System.Diagnostics.ProcessStartInfo
    $start.FileName = $vale
    $start.Arguments = '"--config=' + $config + '" --no-global --ext=.md --output=JSON --no-exit'
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardInput = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = $utf8
    $start.StandardErrorEncoding = $utf8
    $process = [System.Diagnostics.Process]::Start($start)
    $problem = $process.StandardError.ReadToEndAsync()
    # Two blank lines go first. On some computers Windows adds a hidden mark at the start of the
    # stream, and a heading on that same line would not be seen as a heading.
    # A Markdown file that opens with a settings block needs that block on line 1, so it gets none.
    $pad = "`n`n"
    if ($text -match '^---[ \t]*\n') { $pad = '' }
    $data = $utf8.GetBytes($pad + $text)
    try { $process.StandardInput.BaseStream.Write($data, 0, $data.Length); $process.StandardInput.BaseStream.Flush() } catch { }
    try { $process.StandardInput.Close() } catch { }
    $out = $process.StandardOutput.ReadToEnd()
    $process.WaitForExit()

    $reader = New-Object System.Web.Script.Serialization.JavaScriptSerializer
    $reader.MaxJsonLength = [int]::MaxValue
    $json = $null
    try { $json = $reader.DeserializeObject($out) } catch { }
    if ($null -eq $json -or $json.ContainsKey('Code')) {
        $said = ($out + $problem.Result).Trim()
        try { $said = $reader.DeserializeObject($said)['Text'] } catch { }
        Stop-Check ("Vale could not run the rules. It said: $said`r`nThe usual cause is a missing file. Download the linter folder again and keep the check folder inside it.")
    }
    $alerts = New-Object 'System.Collections.Generic.List[object]'
    foreach ($key in $json.Keys) {
        foreach ($a in $json[$key]) {
            $span = 1
            if ($a['Span']) { $span = [int]$a['Span'][0] }
            $alerts.Add(@{ check = [string]$a['Check']; level = [string]$a['Severity']; message = [string]$a['Message']; match = [string]$a['Match']; line = [Math]::Max(0, [int]$a['Line'] - 1 - $pad.Length); span = $span })
        }
    }
    return , $alerts
}

# ---------- report ----------

function Get-ReportPath([string]$path) {
    $stem = [System.IO.Path]::Combine([System.IO.Path]::GetDirectoryName($path), [System.IO.Path]::GetFileNameWithoutExtension($path) + ' - voice report')
    for ($i = 1; ; $i++) {
        $out = $stem + '.html'
        if ($i -gt 1) { $out = "$stem $i.html" }
        if (-not [System.IO.File]::Exists($out)) { return $out }
        # Replace an earlier report from this tool. Never replace anything else.
        $old = [System.IO.File]::ReadAllText($out)
        if ($old.Substring(0, [Math]::Min(400, $old.Length)).Contains($marker)) { return $out }
    }
}

function ConvertTo-Html5([string]$s) { return $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;') }

$short = '(?:^|[\s(\u201c"])(?:[A-Z]|[A-Z]\.[A-Z]|[ap]\.m|Mr|Mrs|Ms|Dr|No|Nos|Inc|Co|Corp|Ltd|St|vs|e\.g|i\.e|Sec|Fig|Vol|approx|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sept?|Oct|Nov|Dec)$'
$startsBlock = '^\s*(?:[-*+]|\d+[.)])\s|^#{1,6}\s|^\s*\||^\s*>'

# The sentence an alert sits in, split into the text before, on and after the flagged words.
function Get-Quote($doc, $a) {
    if ($a.check -eq 'AITells.ReadabilityGrade') { return @('', '', '') }
    $lines = $doc.lines
    $i = [Math]::Max(0, [Math]::Min($a.line, $lines.Count - 1))
    $from = $i; $to = $i; $offset = 0
    while ($from -gt 0 -and $lines[$from - 1].Trim() -and -not [regex]::IsMatch($lines[$from], $startsBlock) -and -not [regex]::IsMatch($lines[$from - 1], '^#{1,6}\s')) { $from-- ; $offset += $lines[$from].Length + 1 }
    while ($to + 1 -lt $lines.Count -and $lines[$to + 1].Trim() -and -not [regex]::IsMatch($lines[$to + 1], $startsBlock) -and -not [regex]::IsMatch($lines[$to], '^#{1,6}\s')) { $to++ }
    $text = $lines[$from]
    for ($k = $from + 1; $k -le $to; $k++) { $text += ' ' + $lines[$k] }
    $lead = [regex]::Match($text, '^\s*(?:[-*+]\s+|#{1,6}\s+)?').Length
    $shown = Get-Plain $text.Substring($lead)
    $match = Clear-Space $a.match
    if ($shown.IndexOf($match, $letterCase) -lt 0) { $match = Clear-Space ([regex]::Replace((Get-Plain $a.match), '^[-*+]\s+', '')) }
    # Of the places the words appear, take the one nearest to where Vale says they are.
    $stop = [Math]::Min($text.Length, [Math]::Max($lead, $offset + $a.span - 1))
    $near = (Get-Plain $text.Substring($lead, $stop - $lead)).Length
    $at = -1
    if ($match) {
        $k = $shown.IndexOf($match, $letterCase)
        while ($k -ge 0) {
            if ($at -lt 0 -or [Math]::Abs($k - $near) -lt [Math]::Abs($at - $near)) { $at = $k }
            if ($k + 1 -ge $shown.Length) { break }
            $k = $shown.IndexOf($match, $k + 1, $letterCase)
        }
    }
    if ($at -lt 0) { return @($shown, '', '') }
    # Find the sentence, or sentences, the words sit in.
    $end = $at + $match.Length; $start = 0; $finish = $shown.Length; $last = 0
    $breaks = New-Object 'System.Collections.Generic.List[int]'
    foreach ($m in [regex]::Matches($shown, '[.!?]+["\u201d\u2019'')\]]*\s+(?=["\u201c\u2018''(\[]?[A-Z0-9])')) {
        if ($shown[$m.Index] -eq '.' -and [regex]::IsMatch($shown.Substring($last, $m.Index - $last), $short)) { continue }
        $last = $m.Index + $m.Length
        $breaks.Add($last)
    }
    foreach ($b in $breaks) { if ($b -le $at) { $start = $b } }
    foreach ($b in $breaks) { if ($b -ge $end) { $finish = $b; break } }
    return @($shown.Substring($start, $at - $start), $shown.Substring($at, $match.Length), $shown.Substring($end, $finish - $end).TrimEnd())
}

function New-Report([string]$name, $doc, $alerts) {
    $groups = New-Object 'System.Collections.Generic.Dictionary[string,object]' $ordinal
    $counts = @{ 'error' = 0; 'warning' = 0; 'suggestion' = 0 }
    $spelling = 0
    foreach ($a in $alerts) {
        if ($a.check -eq 'Vale.Spelling') { $spelling++; $a.level = 'warning' } else { $counts[$a.level]++ }
        if (-not $groups.ContainsKey($a.check)) {
            $groups[$a.check] = @{ id = $a.check; level = $a.level; flags = 0; items = (New-Object 'System.Collections.Generic.List[object]'); seen = (New-Object 'System.Collections.Generic.Dictionary[string,object]' $ordinal) }
        }
        $g = $groups[$a.check]
        $g.flags++
        $q = Get-Quote $doc $a
        if ($once -contains $a.check) { $key = 'w:' + $a.match } else { $key = 's:' + $a.line + $q[0] + '|' + $q[1] }
        if ($g.seen.ContainsKey($key)) { $g.seen[$key].times++; continue }
        $place = ''
        if ($a.line -lt $doc.place.Count) { $place = $doc.place[$a.line] }
        $item = @{ q = $q; place = $place; advice = ($a.message -replace '^CAKE Voice Linter:\s*', ''); times = 1; match = $a.match }
        $g.seen[$key] = $item
        $g.items.Add($item)
    }
    $list = @($groups.Values | Sort-Object @{ Expression = { [int]($_.id -eq 'Vale.Spelling') } }, @{ Expression = { $rank[$_.level] } }, @{ Expression = { - $_.flags } }, @{ Expression = { $_.id } })
    $words = $doc.words.ToString('N0', $inv)
    $o = New-Object System.Text.StringBuilder
    function Out([string]$s) { [void]$o.Append($s).Append("`n") }
    function Rate($n) { return (1000 * $n / $doc.words).ToString('0.0', $inv) }
    function Title($g) { if ($names[$g.id]) { return ConvertTo-Html5 $names[$g.id] }; return ConvertTo-Html5 ($g.id -replace '^.*\.', '') }
    $now = (Get-Date).ToString("MMMM d, yyyy 'at' h:mm tt", [System.Globalization.CultureInfo]::GetCultureInfo('en-US'))

    Out ('<!DOCTYPE html>' + "`n" + '<html lang="en"><head><meta charset="utf-8"><meta name="generator" content="' + $marker + '">')
    Out '<meta http-equiv="Content-Security-Policy" content="default-src ''none''; style-src ''unsafe-inline''">'
    Out ('<meta name="viewport" content="width=device-width, initial-scale=1"><title>Voice report: ' + (ConvertTo-Html5 $name) + '</title>')
    Out ('<style>' + $css + '</style></head><body><main>')
    Out ('<p class="kicker">CAKE Voice Linter</p><h1>' + (ConvertTo-Html5 $name) + '</h1>')
    Out ('<p class="meta">Checked ' + $now + ', from the last saved version. ' + $words + ' words.</p>')
    Out '<p class="care"><strong>This report quotes your draft.</strong> If the draft holds controlled unclassified information (CUI), handle this file the same way. It is saved in the same folder as the draft. Delete it when you are done.</p>'
    if (-not $alerts.Count) { Out '<h2>Nothing flagged</h2><p>No rule found anything in this draft. A person should still read it.</p>' }
    else {
        Out ('<p class="score"><b>' + (Rate ($alerts.Count - $spelling)) + '</b> flags per 1,000 words</p>')
        $apart = ''
        if ($spelling) { $apart = ", and $spelling spelling or name flags counted apart" }
        Out ('<p class="meta">' + $counts['error'] + ' to fix, ' + $counts['warning'] + ' to check, ' + $counts['suggestion'] + ' to consider' + $apart + '. Read each sentence and decide. A flag can be wrong.</p>')
        Out '<table><thead><tr><th>Rule</th><th>Level</th><th class="n">Flags</th><th class="n">Per 1,000 words</th></tr></thead><tbody>'
        for ($i = 0; $i -lt $list.Count; $i++) {
            $g = $list[$i]
            Out ('<tr><td><a href="#g' + $i + '">' + (Title $g) + '</a></td><td>' + $levels[$g.level] + '</td><td class="n">' + $g.flags + '</td><td class="n">' + (Rate $g.flags) + '</td></tr>')
        }
        Out '</tbody></table>'
    }
    for ($i = 0; $i -lt $list.Count; $i++) {
        $g = $list[$i]
        Out ('<section id="g' + $i + '"><p class="kicker ' + $g.level + '">' + $levels[$g.level] + '</p><h2>' + (Title $g) + '</h2>')
        $flags = ' flags, '
        if ($g.flags -eq 1) { $flags = ' flag, ' }
        Out ('<p class="meta">' + $g.flags + $flags + (Rate $g.flags) + ' per 1,000 words</p>')
        if ($g.id -eq 'Vale.Spelling') {
            Out '<p>These words are not in the dictionary. Fix the misspellings. If a word is a real name or term, ask whoever looks after the linter to add it to the accept list, and it will stop showing up.</p><p class="names">'
            $found = foreach ($x in $g.items) { if ($x.times -gt 1) { (ConvertTo-Html5 $x.match) + ' <span>(' + $x.times + ')</span>' } else { ConvertTo-Html5 $x.match } }
            Out ((@($found) -join ', ') + '</p></section>')
            continue
        }
        Out '<ol>'
        foreach ($x in $g.items) {
            $quote = ''
            if ($x.q[0] -or $x.q[1]) {
                $quote = '<blockquote>' + (ConvertTo-Html5 $x.q[0])
                if ($x.q[1]) { $quote += '<mark>' + (ConvertTo-Html5 $x.q[1]) + '</mark>' }
                $quote += (ConvertTo-Html5 $x.q[2]) + '</blockquote>'
            }
            Out ('<li>' + $quote)
            Out ('<p class="advice">' + (ConvertTo-Html5 $x.advice) + '</p>')
            $notes = @()
            if ($x.place -ceq 'Heading') { $notes += 'In a heading' }
            elseif ($x.place -cmatch '^(Table|Footnote|Endnote)') { $notes += $x.place }
            elseif ($x.place) { $notes += 'Under: ' + $x.place }
            if ($x.times -gt 1) { if ($once -contains $g.id) { $notes += "Used $($x.times) times. This is the first." } else { $notes += "$($x.times) times in this sentence" } }
            if ($notes.Count) { Out ('<p class="where">' + (ConvertTo-Html5 ($notes -join '. ')) + '</p>') }
            Out '</li>'
        }
        Out '</ol></section>'
    }
    Out '<footer><p>To find a sentence in Word, copy a few words of it and press Command+F (Mac) or Ctrl+F (Windows). Headers, footers, comments and pictures are not checked.</p>'
    Out ('<p>CAKE Voice Linter, the free part of the <a href="' + $kit + '">CAKE Voice Kit</a> by Surefire Panel.</p></footer></main></body></html>')
    return $o.ToString()
}

$css = @'
body{margin:0;background:#FFF8EC;color:#4E342E;font:17px/1.55 Georgia,'Times New Roman',serif}main{max-width:760px;margin:0 auto;padding:56px 24px 80px}h1{font-size:34px;line-height:1.2;margin:4px 0 8px;overflow-wrap:anywhere}h2{font-size:23px;line-height:1.3;margin:2px 0 4px}.kicker,th,.where,.meta,.advice,footer,td{font-family:'Segoe UI',-apple-system,'Helvetica Neue',Arial,sans-serif}.kicker{font-size:12px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:#1F6B4F;margin:0}.kicker.error{color:#A12F33}.kicker.suggestion{color:#6B4A42}.meta{font-size:14px;color:#6B4A42;margin:0 0 16px}.care{border-top:1px solid #A12F33;border-bottom:1px solid #A12F33;padding:12px 0;margin:24px 0;font-size:15px}.score{font-size:19px;margin:32px 0 0}.score b{font-size:44px;line-height:1;color:#A12F33;margin-right:6px}table{border-collapse:collapse;width:100%;margin:20px 0 0;font-size:14px}th{text-align:left;font-size:12px;color:#6B4A42;border-bottom:1px solid #4E342E;padding:6px 8px 6px 0}td{border-bottom:1px solid #D9C9B0;padding:7px 8px 7px 0}.n{text-align:right;font-variant-numeric:tabular-nums;padding-right:0}a{color:#A12F33}section{border-top:1px solid #4E342E;margin-top:48px;padding-top:16px}ol{list-style:none;margin:0;padding:0}li{padding:16px 0;border-top:1px solid #D9C9B0;break-inside:avoid}blockquote{margin:0 0 6px;overflow-wrap:anywhere}mark{background:#F6E3B4;color:inherit;border-bottom:2px solid #D9A441;padding:0 1px}.advice{font-size:15px;margin:0;color:#1F6B4F;font-weight:600}.where{font-size:13px;color:#6B4A42;margin:4px 0 0}.names span{color:#6B4A42;font-size:14px}footer{border-top:1px solid #4E342E;margin-top:56px;padding-top:16px;font-size:13px;color:#6B4A42}@media print{body{background:#fff}main{padding:0}}
'@

# ---------- one draft, start to finish ----------

function Test-Draft([string]$path, [string]$vale, [string]$config) {
    $path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($path)
    $name = [System.IO.Path]::GetFileName($path)
    $ext = [System.IO.Path]::GetExtension($path).ToLowerInvariant()
    $bytes = $null
    try { $bytes = Read-Bytes $path }
    catch { Stop-Check 'The file could not be opened. Check that it still exists. If it is open in Word, save it, close Word and try again.' }
    if (@('.docx', '.docm', '.dotx', '.dotm') -contains $ext) { $doc = Read-Word $bytes }
    elseif (@('.md', '.markdown') -contains $ext) { $doc = Read-Markdown (ConvertTo-Text $bytes) }
    elseif (@('.txt', '.text') -contains $ext) { $doc = Read-PlainText (ConvertTo-Text $bytes) }
    elseif ($ext -eq '.doc') { Stop-Check 'This is the older .doc format. In Word, use Save As and pick Word Document (.docx), then check that file.' }
    else { Stop-Check 'This tool reads .docx, .md and .txt files. For a PDF, check the Word file it came from.' }
    if (-not $doc.words) { Stop-Check 'There is no text in this file to check.' }

    $alerts = Invoke-Vale (($doc.lines -join "`n") + "`n") $vale $config
    $report = New-Report $name $doc $alerts
    try {
        $out = Get-ReportPath $path
        [System.IO.File]::WriteAllText($out, $report, (New-Object System.Text.UTF8Encoding($true)))
    }
    catch { Stop-Check 'The report could not be saved next to the draft, because this folder does not let you add files or its path is too long. Copy the draft to a folder where you can save, one approved for what the draft contains, and check it there.' }
    $flags = ' flags in '
    if ($alerts.Count -eq 1) { $flags = ' flag in ' }
    Write-Host "Checked: $name"
    Write-Host ([string]$alerts.Count + $flags + $doc.words.ToString('N0', $inv) + ' words.')
    Write-Host "Report:  $out"
    Write-Host 'The report quotes your draft. If the draft holds CUI, handle the report the same way.'
    if (-not $NoOpen) { Invoke-Item -LiteralPath $out }
}

# ---------- start ----------

$vale = Find-Vale
if (-not $vale) {
    Write-Host ''
    Write-Host 'Vale is not installed on this computer, so nothing was checked.'
    Write-Host 'Install it with:  winget install -e --id errata-ai.Vale'
    Write-Host 'Or download it from https://github.com/vale-cli/vale/releases and put vale.exe in this folder:'
    Write-Host $here
    Close-Window 2
}

# When a file was dropped on check-draft.cmd, take the names from the full command line. See the note there.
if ($dropped -and $env:CAKE_CMDLINE) {
    $line = $env:CAKE_CMDLINE
    $cut = $line.IndexOf('check-draft.cmd', $letterCase) + 'check-draft.cmd'.Length
    $line = $line.Substring($cut)
    if ($line.StartsWith('"')) { $line = $line.Substring(1) }
    # An odd number of quote marks means the last one closes the whole command, not a file name.
    if (([regex]::Matches($line, '"').Count % 2) -and $line.EndsWith('"')) { $line = $line.Substring(0, $line.Length - 1) }
    $Files = @(foreach ($m in [regex]::Matches($line, '"([^"]+)"|([^ "]+)')) { if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value } })
    if ($Files -contains '-NoOpen') { $NoOpen = $true; $Files = @($Files | Where-Object { $_ -ne '-NoOpen' }) }
}
$Files = @($Files | Where-Object { $_ })
if (-not $Files.Count) { $Files = @(Select-Drafts | Where-Object { $_ }) }
if (-not $Files.Count) { Write-Host 'No file was picked, so nothing was checked.'; Close-Window 0 }

$failed = 0
foreach ($file in $Files) {
    Write-Host ''
    try { Test-Draft $file $vale (Join-Path $root 'vale-offline.ini') }
    catch {
        $failed++
        Write-Host "NOT CHECKED: $([System.IO.Path]::GetFileName($file))"
        if ($_.Exception -is [System.ApplicationException]) { Write-Host $_.Exception.Message }
        else { Write-Host "Something went wrong: $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))" }
    }
}
if ($failed) { Close-Window 3 } # not 1: check-draft.cmd reads 1 as "PowerShell itself was stopped"
Close-Window 0
