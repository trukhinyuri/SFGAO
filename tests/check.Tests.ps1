# Run with Pester 5: Invoke-Pester
BeforeAll { $check = Join-Path $PSScriptRoot '..\check.ps1' }

Describe 'check.ps1' {
    It 'finds a folder of the file system' {
        $item = & $check $env:windir
        $item.Error | Should -BeNullOrEmpty
        $item.Attributes | Should -Contain 'FILESYSTEM'
        $item.Attributes | Should -Contain 'FOLDER'
    }

    It 'finds a file' {
        $item = & $check (Join-Path $env:windir 'explorer.exe')
        $item.Attributes | Should -Contain 'FILESYSTEM'
        $item.Attributes | Should -Not -Contain 'FOLDER'
    }

    It 'finds a virtual folder that leads to the file system' {
        $item = & $check 'shell:MyComputerFolder'
        $item.Attributes | Should -Contain 'FOLDER'
        $item.Attributes | Should -Contain 'FILESYSANCESTOR'
        $item.Attributes | Should -Not -Contain 'FILESYSTEM'
    }

    It 'reports a path that the Shell cannot parse' {
        $item = & $check 'C:\no such folder'
        $item.Error | Should -BeLike '0x80070002 *'
        $item.Attributes | Should -HaveCount 0
    }

    It 'takes several paths and the output of Get-ChildItem' {
        & $check $env:windir, 'shell:MyComputerFolder' | Should -HaveCount 2
        $children = @(Get-ChildItem $env:windir -Directory | Select-Object -First 3)
        ($children | & $check).Path | Should -Be $children.FullName
    }

    It 'names every bit of the value' {
        foreach ($item in & $check $env:windir, 'shell:MyComputerFolder', 'shell:ControlPanelFolder') {
            $source = Get-Content $check -Raw
            $sum = 0L
            foreach ($name in $item.Attributes) { $sum += [Convert]::ToInt64([regex]::Match($source, "\b$name\s+= 0x(\w{8})L").Groups[1].Value, 16) }
            '0x{0:X8}' -f $sum | Should -Be $item.Value
        }
    }
}
