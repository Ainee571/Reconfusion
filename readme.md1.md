# RECONFUSION Scanner

> **Automated Multi-Tool Web & Network Security Scanner**

RECONFUSION Scanner is a Bash-based security assessment utility that
automates a repeatable workflow for authorized cybersecurity testing. It
combines **Nmap, Nikto, Nuclei, and WhatWeb** behind a single command
and stores each tool's output separately for later analysis.

## Features

-   One-command execution: `./scan.sh <TARGET>`
-   Nmap network/service discovery
-   Nikto web-server security checks
-   Nuclei template-based vulnerability and exposure detection
-   WhatWeb web-technology fingerprinting
-   Separate result files for each scanner
-   Simple terminal progress messages
-   Bash-based and easy to extend
-   Designed for Kali Linux and other Linux environments

## Project Workflow

``` text
Target
  |
  +--> Nmap
  |
  +--> Nikto
  |
  +--> Nuclei
  |
  +--> WhatWeb
  |
  +--> Saved Results
```

## Project Structure

``` text
reconfusion/
├── scan.sh
├── results/
│   └── nmap.txt
└── TXT/
    ├── nikto.txt
    ├── nuclei.txt
    └── whatweb.txt
```

  Component            Purpose
  -------------------- -----------------------------
  `scan.sh`            Main Bash automation script
  `results/nmap.txt`   Nmap output
  `TXT/nikto.txt`      Nikto output
  `TXT/nuclei.txt`     Nuclei output
  `TXT/whatweb.txt`    WhatWeb output

## Requirements

Recommended environment: **Kali Linux**.

Verify the required tools:

``` bash
nmap --version
nikto -Version
nuclei -version
whatweb --version
```

The project also requires Bash and network access appropriate to the
authorized assessment.

## Installation

Open the project directory:

``` bash
cd ~/Desktop/reconfusion
```

Make the script executable:

``` bash
chmod +x scan.sh
```

Verify the files:

``` bash
ls -lh
```

## Usage

Run the complete scanner with an authorized IP address or domain:

``` bash
./scan.sh <TARGET>
```

Example:

``` bash
./scan.sh 192.168.106.129
```

Domain example:

``` bash
./scan.sh example.com
```

The script runs the configured scanners sequentially and saves their
outputs instead of requiring separate manual commands.

## Output

After completion, inspect the result directories:

``` bash
ls -lh results/
ls -lh TXT/
```

Read individual results:

``` bash
cat results/nmap.txt
cat TXT/nikto.txt
cat TXT/nuclei.txt
cat TXT/whatweb.txt
```

For long files:

``` bash
less results/nmap.txt
```

## Tool Roles

### Nmap

Used for network discovery, port scanning, and service/version
identification.

### Nikto

Used for web-server security checks and identification of common
web-server issues and misconfigurations.

### Nuclei

Used for template-based detection of known vulnerabilities, exposures,
and security findings supported by the installed templates.

### WhatWeb

Used to fingerprint web technologies, frameworks, servers, and related
components exposed by a web application.

## Why Use Multiple Tools?

Each scanner provides a different view of the target:

-   **Nmap:** network and service visibility
-   **Nikto:** web-server security checks
-   **Nuclei:** vulnerability/exposure detection
-   **WhatWeb:** technology fingerprinting

Combining these outputs provides broader initial visibility than relying
on a single scanner.

## Example Completion Summary

A typical final summary can look like:

``` text
========================================
        ALL SCANS COMPLETED
========================================

Nmap    : results/nmap.txt
Nikto   : TXT/nikto.txt
Nuclei  : TXT/nuclei.txt
WhatWeb : TXT/whatweb.txt
```

## Advantages

-   Reduces repetitive terminal work
-   Standardizes the scanning workflow
-   Keeps results organized
-   Makes demonstrations easier
-   Makes results easier to collect and review
-   Provides a reusable Bash automation framework

## Limitations

RECONFUSION is an automation wrapper around existing security tools; it
does not replace professional security testing.

Results can be affected by firewalls, WAFs, network filtering, service
availability, tool versions, scan configuration, and Nuclei template
coverage. Findings should be manually validated before being treated as
confirmed vulnerabilities.

## Responsible Use

**Only scan systems that you own or have explicit permission to
assess.**

This project is intended for:

-   Cybersecurity education
-   Authorized penetration-testing labs
-   CTF/lab environments
-   Internal security assessments
-   Systems owned by the tester
-   Systems for which appropriate written permission has been obtained

Do not use the tool for unauthorized scanning, access, disruption, or
exploitation.

## Troubleshooting

### Permission denied

``` bash
chmod +x scan.sh
./scan.sh <TARGET>
```

### Tool not found

``` bash
command -v nmap
command -v nikto
command -v nuclei
command -v whatweb
```

If a command returns no path, install/configure the missing tool in your
authorized lab environment.

### Scan takes a long time

Scan duration depends on the target, network latency, number of ports,
web-server behavior, filtering, and the number of Nuclei templates being
checked.

## Future Enhancements

Potential future improvements include:

-   Target-specific result directories
-   Timestamped scan sessions
-   HTML/PDF report generation
-   Automated result summarization
-   Severity classification
-   Configuration files
-   Dependency checking
-   Quick/standard/deep scan profiles
-   Additional authorized security tools
-   Optional AI-assisted report generation

## Project Identity

### RECONFUSION Scanner

**Tagline:** *One Command. Multiple Security Insights.*

## Project Summary

RECONFUSION Scanner demonstrates practical Linux and Bash automation by
combining four security tools into one repeatable workflow. The user
supplies a target once, the script runs the configured scanners, and the
outputs are stored separately for further analysis and reporting.

## Disclaimer

This project is provided for educational and authorized
security-assessment purposes only. The operator is responsible for
obtaining appropriate authorization before scanning any system, network,
application, IP address, or domain. The project authors are not
responsible for misuse, unauthorized scanning, damage, or violations
resulting from improper use.
