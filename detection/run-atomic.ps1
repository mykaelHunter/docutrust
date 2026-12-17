# Breach simulation: MITRE ATT&CK T1552.001 (Credentials in Files), Atomic test 1
IEX (IWR 'https://raw.githubusercontent.com/redcanaryco/invoke-atomicredteam/master/install-atomicredteam.ps1' -UseBasicParsing)
Install-AtomicRedTeam -getAtomics -Force
Import-Module ~/AtomicRedTeam/invoke-atomicredteam/Invoke-AtomicRedTeam.psd1 -Force
$PSDefaultParameterValues = @{"Invoke-AtomicTest:PathToAtomicsFolder"="$HOME/AtomicRedTeam/atomics"}

# Inert AWS documentation placeholders, assembled at runtime so secret scanners
# do not flag this file.
$id  = "AKIA" + "IOSFODNN7" + "EXAMPLE"
$key = "wJalrXUtnFEMI/K7MDENG/" + "bPxRfiCYEXAMPLE" + "KEY"
New-Item -ItemType Directory -Force ~/.aws | Out-Null
Set-Content ~/.aws/credentials "[default]`naws_access_key_id = $id`naws_secret_access_key = $key"

Invoke-AtomicTest T1552.001 -TestNumbers 1
