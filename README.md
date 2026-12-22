# How the Windows Shell sees a path

[![test](https://github.com/trukhinyuri/SFGAO/actions/workflows/test.yml/badge.svg)](https://github.com/trukhinyuri/SFGAO/actions/workflows/test.yml)

`check.ps1` shows the [SFGAO attributes](https://learn.microsoft.com/windows/win32/shell/sfgao)
of a file, a folder, a network path or a virtual folder. Use it to find out why
a file dialog, a drag and drop or a Shell extension treats a place differently.

```powershell
PS> .\check.ps1 C:\Windows, shell:PicturesLibrary | Where-Object Attributes -notcontains FILESYSTEM

Path                  Value      Attributes                               Error
----                  -----      ----------                               -----
shell:PicturesLibrary 0xB080007D {CANCOPY, CANLINK, STORAGE, CANRENAME…}
```

It needs Windows 10 or 11 and nothing else. It works in Windows PowerShell 5.1
and PowerShell 7, on x64 and ARM64.

## Usage

```powershell
.\check.ps1 '\\wsl$\Ubuntu'                          # one path
.\check.ps1 shell:Downloads, shell:MyComputerFolder  # several
Get-ChildItem C:\ | .\check.ps1                      # from the pipeline
(.\check.ps1 shell:Downloads).Attributes             # all names, one per line
```

Each result has the `Path`, the raw `Value`, the names in `Attributes`, and an
`Error` when the Shell cannot parse the path, for example
`0x80070002 The system cannot find the file specified.`

If Windows refuses to run the script, start it with
`powershell -ExecutionPolicy Bypass -File .\check.ps1 C:\Windows`.

## Three attributes that matter for file dialogs

| Path | `FOLDER` | `FILESYSANCESTOR` | `FILESYSTEM` |
|---|:-:|:-:|:-:|
| `C:\Windows` | ✓ | ✓ | ✓ |
| `\\wsl$\Ubuntu` | ✓ | ✓ | ✓ |
| `\\wsl.localhost` | ✓ | ✓ | |
| `shell:PicturesLibrary` | ✓ | ✓ | |
| `shell:MyComputerFolder` (This PC) | ✓ | ✓ | |
| `shell:ControlPanelFolder` | ✓ | | |

These are results from GitHub's `windows-latest` machine.

- `FILESYSTEM`: the item is a real file or folder, and its name is a Win32 path.
- `FILESYSANCESTOR`: the item is such a folder, or has one somewhere below it.
  Libraries and *This PC* are like this: you can browse through them to files,
  but they have no path of their own.
- A dialog with [`FOS_FORCEFILESYSTEM`](https://learn.microsoft.com/windows/win32/api/shobjidl_core/ne-shobjidl_core-_fileopendialogoptions)
  returns only items with `FILESYSTEM`. If your application needs a path, set
  this option.

## License

[MIT](LICENSE)
