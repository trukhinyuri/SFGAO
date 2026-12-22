#Requires -Version 5.1
<#
.SYNOPSIS
    Shows how the Windows Shell sees a path: its SFGAO attributes.

.DESCRIPTION
    Asks SHParseDisplayName about each path and returns an object with the
    names of all attributes that are set. A path that the Shell cannot parse
    gives an object with the error instead.

.PARAMETER Path
    What the Shell can parse: a file or folder, a network path, a shell: name
    such as shell:PicturesLibrary, or a ::{CLSID}. Asked for when missing.

.EXAMPLE
    .\check.ps1 C:\Windows, shell:MyComputerFolder

.EXAMPLE
    Get-ChildItem C:\ | .\check.ps1 | Where-Object Attributes -notcontains FILESYSTEM

.LINK
    https://learn.microsoft.com/windows/win32/shell/sfgao
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromPipeline, ValueFromPipelineByPropertyName)]
    [Alias('FullName')]
    [string[]]$Path
)

begin {
    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest

    # Every attribute in the documentation, without the masks that combine them.
    $names = [ordered]@{
        CANCOPY         = 0x00000001L
        CANMOVE         = 0x00000002L
        CANLINK         = 0x00000004L
        STORAGE         = 0x00000008L
        CANRENAME       = 0x00000010L
        CANDELETE       = 0x00000020L
        HASPROPSHEET    = 0x00000040L
        DROPTARGET      = 0x00000100L
        SYSTEM          = 0x00001000L
        ENCRYPTED       = 0x00002000L
        ISSLOW          = 0x00004000L
        GHOSTED         = 0x00008000L
        LINK            = 0x00010000L
        SHARE           = 0x00020000L
        READONLY        = 0x00040000L
        HIDDEN          = 0x00080000L
        NONENUMERATED   = 0x00100000L
        NEWCONTENT      = 0x00200000L
        STREAM          = 0x00400000L
        STORAGEANCESTOR = 0x00800000L
        VALIDATE        = 0x01000000L
        REMOVABLE       = 0x02000000L
        COMPRESSED      = 0x04000000L
        BROWSABLE       = 0x08000000L
        FILESYSANCESTOR = 0x10000000L
        FOLDER          = 0x20000000L
        FILESYSTEM      = 0x40000000L
        HASSUBFOLDER    = 0x80000000L
    }

    if (-not ('ShellParse.Native' -as [type])) {
        Add-Type -Namespace ShellParse -Name Native -MemberDefinition @'
[DllImport("shell32.dll", CharSet = CharSet.Unicode)]
public static extern int SHParseDisplayName(string name, IntPtr bindContext, out IntPtr idList, uint query, out uint attributes);
'@
    }

    function Get-ShellAttribute([string]$Name) {
        $idList = [IntPtr]::Zero
        [uint32]$value = 0
        $result = [ShellParse.Native]::SHParseDisplayName($Name, [IntPtr]::Zero, [ref]$idList, [uint32]::MaxValue, [ref]$value)
        [Runtime.InteropServices.Marshal]::FreeCoTaskMem($idList)
        $failure = $null
        if ($result -ne 0) {
            $value = 0
            $failure = '0x{0:X8} {1}' -f $result, [Runtime.InteropServices.Marshal]::GetExceptionForHR($result).Message
        }
        [pscustomobject]@{
            Path       = $Name
            Value      = '0x{0:X8}' -f $value
            Attributes = [string[]]@($names.Keys | Where-Object { [long]$value -band $names[$_] })
            Error      = $failure
        }
    }
}

process {
    if (-not $Path) { $Path = Read-Host 'Path, for example C:\Windows or shell:PicturesLibrary' }
    foreach ($item in $Path) { Get-ShellAttribute $item }
}
