#!/bin/bash

# ============================================================
#                 RECONFUSION SCANNER
#       AI-POWERED SECURITY ASSESSMENT TOOL
#
# Nmap + Nikto + Nuclei + WhatWeb + Gemini AI
# TXT + Professional HTML Report
# ============================================================

TARGET="$1"

# ---------------- COLORS ----------------

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
RESET='\033[0m'

# ---------------- FUNCTIONS ----------------

success() {
    echo -e "${GREEN}[✓]${RESET} $1"
}

info() {
    echo -e "${CYAN}[•]${RESET} $1"
}

warning() {
    echo -e "${YELLOW}[!]${RESET} $1"
}

error() {
    echo -e "${RED}[✗]${RESET} $1"
}

# ============================================================
# TARGET CHECK
# ============================================================

if [ -z "$TARGET" ]; then
    echo ""
    echo "Usage:"
    echo "  ./scan.sh <IP-or-Domain>"
    echo ""
    echo "Example:"
    echo "  ./scan.sh 192.168.106.129"
    echo ""
    exit 1
fi

# ============================================================
# GEMINI API KEY CHECK
# ============================================================

if [ -z "$GEMINI_API_KEY" ]; then
    error "GEMINI_API_KEY is not set."
    echo ""
    echo 'Run: export GEMINI_API_KEY="YOUR_API_KEY"'
    echo ""
    exit 1
fi

# ============================================================
# TOOL CHECK
# ============================================================

for TOOL in nmap nikto nuclei whatweb curl jq sed grep; do

    if ! command -v "$TOOL" >/dev/null 2>&1; then
        error "$TOOL is not installed."
        exit 1
    fi

done

# ============================================================
# TARGET FOLDER
# ============================================================

SAFE_TARGET=$(echo "$TARGET" | sed 's#[/: ]#_#g')

mkdir -p "$SAFE_TARGET"

# ============================================================
# FILES
# ============================================================

NMAP_FILE="$SAFE_TARGET/nmap_${SAFE_TARGET}.txt"
NIKTO_FILE="$SAFE_TARGET/nikto_${SAFE_TARGET}.txt"
NUCLEI_FILE="$SAFE_TARGET/nuclei_${SAFE_TARGET}.txt"
WHATWEB_FILE="$SAFE_TARGET/whatweb_${SAFE_TARGET}.txt"

COMBINED_FILE="$SAFE_TARGET/combined_results.txt"

AI_TXT="$SAFE_TARGET/AI_Security_Report.txt"
AI_HTML="$SAFE_TARGET/AI_Security_Report.html"

GEMINI_JSON="$SAFE_TARGET/gemini_response.json"

REQUEST_FILE="$SAFE_TARGET/gemini_request.json"

# ============================================================
# BANNER
# ============================================================

clear

echo -e "${CYAN}"
echo "============================================================"
echo "                 RECONFUSION SCANNER"
echo "          AI-POWERED SECURITY ASSESSMENT"
echo "============================================================"
echo -e "${RESET}"

echo -e "${WHITE}Target:${RESET} $TARGET"
echo -e "${WHITE}Folder:${RESET} $SAFE_TARGET/"
echo ""

# ============================================================
# 1. NMAP
# ============================================================

echo -e "${MAGENTA}[1/4] NMAP${RESET}"
echo "Running service and port discovery..."
echo "Result: $NMAP_FILE"
echo ""

nmap -sV "$TARGET" -oN "$NMAP_FILE" >/dev/null 2>&1

if [ $? -eq 0 ]; then
    success "Nmap completed."
else
    warning "Nmap returned an error."
fi

# ============================================================
# CHECK WEB SERVICE
# ============================================================

WEB_URL=""

if grep -Eq "80/tcp[[:space:]]+open|443/tcp[[:space:]]+open" "$NMAP_FILE"; then

    if grep -Eq "443/tcp[[:space:]]+open" "$NMAP_FILE"; then
        WEB_URL="https://$TARGET"
    else
        WEB_URL="http://$TARGET"
    fi

fi

# ============================================================
# 2. NIKTO
# ============================================================

echo ""
echo -e "${MAGENTA}[2/4] NIKTO${RESET}"

if [ -n "$WEB_URL" ]; then

    echo "Web service detected."
    echo "Running Nikto..."
    echo "Result: $NIKTO_FILE"
    echo ""

    nikto -h "$WEB_URL" -o "$NIKTO_FILE" >/dev/null 2>&1

    if [ -s "$NIKTO_FILE" ]; then
        success "Nikto completed and produced output."
    else
        echo "Nikto completed but produced no findings." > "$NIKTO_FILE"
        warning "Nikto found no reportable findings."
    fi

else

    echo "No HTTP/HTTPS service detected by Nmap."
    echo "Nikto was not applicable to this target." > "$NIKTO_FILE"
    warning "Nikto skipped."

fi

# ============================================================
# 3. NUCLEI
# ============================================================

echo ""
echo -e "${MAGENTA}[3/4] NUCLEI${RESET}"

if [ -n "$WEB_URL" ]; then

    echo "Running Nuclei..."
    echo "Result: $NUCLEI_FILE"
    echo ""

    nuclei -u "$WEB_URL" -o "$NUCLEI_FILE" >/dev/null 2>&1

    if [ -s "$NUCLEI_FILE" ]; then
        success "Nuclei completed and produced findings."
    else
        echo "No Nuclei findings detected." > "$NUCLEI_FILE"
        warning "Nuclei completed with no findings."
    fi

else

    echo "No HTTP/HTTPS service detected by Nmap."
    echo "Nuclei was not applicable to this target." > "$NUCLEI_FILE"
    warning "Nuclei skipped."

fi

# ============================================================
# 4. WHATWEB
# ============================================================

echo ""
echo -e "${MAGENTA}[4/4] WHATWEB${RESET}"

if [ -n "$WEB_URL" ]; then

    echo "Running WhatWeb..."
    echo "Result: $WHATWEB_FILE"
    echo ""

    whatweb "$WEB_URL" --log-verbose="$WHATWEB_FILE" >/dev/null 2>&1

    if [ -s "$WHATWEB_FILE" ]; then
        success "WhatWeb completed."
    else
        echo "No WhatWeb information detected." > "$WHATWEB_FILE"
        warning "WhatWeb produced no information."
    fi

else

    echo "No HTTP/HTTPS service detected by Nmap."
    echo "WhatWeb was not applicable to this target." > "$WHATWEB_FILE"
    warning "WhatWeb skipped."

fi

# ============================================================
# COMBINE RESULTS
# ============================================================

echo ""
echo "------------------------------------------------------------"
info "Combining tool results..."
echo ""

cat > "$COMBINED_FILE" <<EOF
============================================================
RECONFUSION SCANNER
COMBINED SECURITY RESULTS
============================================================

TARGET:
$TARGET

DATE:
$(date)

============================================================
NMAP
============================================================

EOF

cat "$NMAP_FILE" >> "$COMBINED_FILE"

cat >> "$COMBINED_FILE" <<EOF


============================================================
NIKTO
============================================================

EOF

cat "$NIKTO_FILE" >> "$COMBINED_FILE"

cat >> "$COMBINED_FILE" <<EOF


============================================================
NUCLEI
============================================================

EOF

cat "$NUCLEI_FILE" >> "$COMBINED_FILE"

cat >> "$COMBINED_FILE" <<EOF


============================================================
WHATWEB
============================================================

EOF

cat "$WHATWEB_FILE" >> "$COMBINED_FILE"

cat >> "$COMBINED_FILE" <<EOF


============================================================
END OF SCAN RESULTS
============================================================
EOF

success "Combined results created."

# ============================================================
# GEMINI AI ANALYSIS
# ============================================================

echo ""
echo -e "${MAGENTA}[5/6] GEMINI AI ANALYSIS${RESET}"
echo "Analyzing real scanner results..."
echo "Generating professional vulnerability assessment..."
echo ""

PROMPT=$(cat <<EOF
You are a professional cybersecurity vulnerability assessment analyst.

You are analyzing scanner results for an AUTHORIZED security assessment.

TARGET:
$TARGET

Your task is to create a professional vulnerability assessment report.

IMPORTANT RULES:

1. Analyze ONLY the scanner evidence provided below.
2. Never invent vulnerabilities.
3. Never assume a vulnerability without evidence.
4. Clearly distinguish:
   - Confirmed findings
   - Potential findings
   - Security observations
   - Informational findings
5. Do not provide exploitation instructions.
6. Do not provide attack payloads.
7. Do not invent CVE numbers.
8. Do not invent CVSS scores.
9. Assign severity only when supported by scanner evidence.
10. If there are no findings, clearly say that no reportable vulnerabilities were detected.
11. Recommendations must be defensive and practical.
12. The report is for a university cybersecurity project.
13. Write in professional cybersecurity terminology.

CREATE THE REPORT AS VALID HTML FRAGMENTS.

Do NOT generate:
- <html>
- <head>
- <body>
- <title>

The Bash script will provide those elements.

Use only these HTML elements where appropriate:

<h2>
<h3>
<p>
<table>
<thead>
<tbody>
<tr>
<th>
<td>
<div>
<span>
<ul>
<li>
<strong>

Do not use JavaScript.

Do not use external CSS.

Use CSS classes such as:

section
finding
severity-critical
severity-high
severity-medium
severity-low
severity-info
risk-summary
evidence
recommendation

REPORT STRUCTURE:

1. Executive Summary

Include:
- Overall security posture
- Important observations
- General risk level

2. Target Information

Include:
- Target
- Assessment date
- Assessment type

3. Discovered Services

Summarize services and ports identified by Nmap.

4. Security Posture

Explain the overall security condition based only on evidence.

5. Vulnerability Findings

For every evidence-supported vulnerability include:

- Finding
- Severity
- Affected Service
- Evidence
- Explanation
- Potential Impact
- Recommended Fix

6. Informational Findings

Include useful observations that are not vulnerabilities.

7. Tool Results Summary

Include:

- Nmap
- Nikto
- Nuclei
- WhatWeb

8. Overall Risk Assessment

Provide:
- Risk level
- Reasoning based on evidence

9. Security Score

Provide a reasonable score only when scanner evidence supports it.

If there is insufficient evidence for a meaningful score, state that the score is indicative only.

10. Priority Remediation Plan

Use priority levels:

Priority 1
Priority 2
Priority 3

11. Final Security Assessment

Provide a concise professional conclusion.

IMPORTANT:

The HTML must be clean and readable.

Use tables where they improve presentation.

Use severity labels such as:

Critical
High
Medium
Low
Informational

Do not include Markdown code fences.

Do not output explanations outside the report.

============================================================
SCANNER RESULTS BEGIN
============================================================

$(cat "$COMBINED_FILE")

============================================================
SCANNER RESULTS END
============================================================
EOF
)

# ============================================================
# CREATE GEMINI JSON REQUEST
# ============================================================

jq -n \
    --arg prompt "$PROMPT" \
    '{
        contents: [
            {
                role: "user",
                parts: [
                    {
                        text: $prompt
                    }
                ]
            }
        ],
        generationConfig: {
            maxOutputTokens: 12000
        }
    }' > "$REQUEST_FILE"

# ============================================================
# GEMINI API REQUEST
# ============================================================

info "Connecting to Gemini API..."

curl -sS \
    -X POST \
    "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent" \
    -H "Content-Type: application/json" \
    -H "x-goog-api-key: $GEMINI_API_KEY" \
    -d @"$REQUEST_FILE" \
    > "$GEMINI_JSON"

# ============================================================
# REMOVE TEMP REQUEST
# ============================================================

rm -f "$REQUEST_FILE"

# ============================================================
# GEMINI ERROR CHECK
# ============================================================

if ! jq empty "$GEMINI_JSON" >/dev/null 2>&1; then

    error "Gemini returned invalid JSON."

    echo ""
    echo "Raw API response:"
    cat "$GEMINI_JSON"
    echo ""

    exit 1

fi

if jq -e '.error' "$GEMINI_JSON" >/dev/null 2>&1; then

    error "Gemini API failed."

    echo ""
    echo "API ERROR:"
    jq -r '.error.message // "Unknown error"' "$GEMINI_JSON"

    echo ""
    echo "API response saved to:"
    echo "$GEMINI_JSON"
    echo ""

    exit 1

fi

# ============================================================
# EXTRACT GEMINI REPORT
# ============================================================

REPORT=$(jq -r '.candidates[0].content.parts[0].text // empty' "$GEMINI_JSON")

if [ -z "$REPORT" ]; then

    error "Gemini returned an empty response."

    echo ""
    echo "Full Gemini response:"
    cat "$GEMINI_JSON"
    echo ""

    exit 1

fi

# ============================================================
# CLEAN AI HTML
# ============================================================

# Remove Markdown code fences if Gemini accidentally adds them.
REPORT=$(printf '%s' "$REPORT" | sed \
    -e 's/^```html[[:space:]]*$//' \
    -e 's/^```[[:space:]]*$//')

# Remove accidental full-document wrappers.
REPORT=$(printf '%s' "$REPORT" | sed \
    -e 's/<!DOCTYPE html>//g' \
    -e 's/<html[^>]*>//g' \
    -e 's#</html>##g' \
    -e 's/<head[^>]*>//g' \
    -e 's#</head>##g' \
    -e 's/<body[^>]*>//g' \
    -e 's#</body>##g')

success "Gemini analysis completed."

# ============================================================
# TXT REPORT
# ============================================================

cat > "$AI_TXT" <<EOF
============================================================
             RECONFUSION SCANNER
       AI SECURITY ASSESSMENT REPORT
============================================================

TARGET:
$TARGET

GENERATED:
$(date)

ANALYSIS ENGINE:
Gemini 3.6 Flash

============================================================

$REPORT

============================================================
                  END OF REPORT
============================================================
EOF

success "AI TXT report created."

# ============================================================
# HTML REPORT
# ============================================================

echo ""
echo -e "${MAGENTA}[6/6] HTML REPORT${RESET}"
echo "Creating professional HTML file..."
echo ""

# ============================================================
# HTML ESCAPING
# ============================================================

HTML_TARGET=$(printf '%s' "$TARGET" | \
sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/"/\&quot;/g')

# ============================================================
# CREATE PROFESSIONAL HTML
# ============================================================

cat > "$AI_HTML" <<EOF
<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<meta name="description"
      content="RECONFUSION SCANNER AI Security Assessment Report">

<title>RECONFUSION SCANNER - Security Assessment</title>

<style>

* {
    box-sizing: border-box;
}

body {
    margin: 0;
    padding: 0;
    background: #eef2f7;
    color: #1f2937;
    font-family:
        -apple-system,
        BlinkMacSystemFont,
        "Segoe UI",
        Arial,
        sans-serif;
    line-height: 1.6;
}

.header {
    background:
        linear-gradient(
            135deg,
            #0f172a,
            #1e293b
        );

    color: white;
    padding: 55px 25px;
    text-align: center;
}

.header h1 {
    margin: 0;
    font-size: 38px;
    letter-spacing: 1px;
}

.header p {
    margin-top: 10px;
    color: #cbd5e1;
    font-size: 17px;
}

.container {
    max-width: 1150px;
    margin: 35px auto;
    padding: 0 20px;
}

.card {
    background: white;
    padding: 30px;
    margin-bottom: 25px;
    border-radius: 14px;
    box-shadow:
        0 5px 20px rgba(15, 23, 42, 0.08);
}

.meta-grid {
    display: grid;
    grid-template-columns:
        repeat(auto-fit, minmax(230px, 1fr));
    gap: 18px;
}

.meta-box {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 10px;
    padding: 18px;
}

.meta-label {
    color: #64748b;
    font-size: 13px;
    text-transform: uppercase;
    font-weight: bold;
    letter-spacing: 0.5px;
}

.meta-value {
    margin-top: 5px;
    font-size: 17px;
    font-weight: 600;
    word-break: break-word;
}

.report-content {
    line-height: 1.75;
}

.report-content h2 {
    margin-top: 35px;
    padding-bottom: 10px;
    border-bottom: 2px solid #e2e8f0;
    color: #0f172a;
}

.report-content h3 {
    margin-top: 25px;
    color: #334155;
}

.report-content table {
    width: 100%;
    border-collapse: collapse;
    margin: 20px 0;
    overflow: hidden;
    border-radius: 8px;
}

.report-content th {
    background: #1e293b;
    color: white;
    padding: 13px;
    text-align: left;
}

.report-content td {
    border: 1px solid #e2e8f0;
    padding: 12px;
    vertical-align: top;
}

.report-content tr:nth-child(even) {
    background: #f8fafc;
}

.report-content ul {
    padding-left: 25px;
}

.report-content li {
    margin-bottom: 7px;
}

.finding {
    background: #f8fafc;
    border-left: 5px solid #64748b;
    padding: 20px;
    margin: 20px 0;
    border-radius: 8px;
}

.severity-critical {
    border-left-color: #7f1d1d;
}

.severity-high {
    border-left-color: #dc2626;
}

.severity-medium {
    border-left-color: #d97706;
}

.severity-low {
    border-left-color: #2563eb;
}

.severity-info {
    border-left-color: #64748b;
}

.risk-summary {
    background: #f1f5f9;
    border-radius: 10px;
    padding: 20px;
    margin: 20px 0;
}

.evidence {
    background: #0f172a;
    color: #e2e8f0;
    padding: 18px;
    border-radius: 8px;
    overflow-x: auto;
    font-family: "Courier New", monospace;
    white-space: pre-wrap;
}

.recommendation {
    background: #f0fdf4;
    border-left: 5px solid #16a34a;
    padding: 18px;
    border-radius: 8px;
}

.footer {
    text-align: center;
    padding: 35px 20px;
    color: #64748b;
    font-size: 14px;
}

.badge {
    display: inline-block;
    padding: 5px 12px;
    border-radius: 999px;
    font-size: 12px;
    font-weight: bold;
    background: #e2e8f0;
}

@media print {

    body {
        background: white;
    }

    .card {
        box-shadow: none;
        border: 1px solid #ddd;
    }

    .header {
        background: #0f172a;
    }

}

@media (max-width: 700px) {

    .header h1 {
        font-size: 28px;
    }

    .card {
        padding: 20px;
    }

    .report-content table {
        font-size: 13px;
    }

}

</style>

</head>

<body>

<div class="header">

    <h1>RECONFUSION SCANNER</h1>

    <p>
        AI-Powered Cybersecurity Vulnerability Assessment
    </p>

</div>

<div class="container">

    <div class="card">

        <div class="meta-grid">

            <div class="meta-box">

                <div class="meta-label">
                    Target
                </div>

                <div class="meta-value">
                    $HTML_TARGET
                </div>

            </div>

            <div class="meta-box">

                <div class="meta-label">
                    Assessment Date
                </div>

                <div class="meta-value">
                    $(date)
                </div>

            </div>

            <div class="meta-box">

                <div class="meta-label">
                    Analysis Engine
                </div>

                <div class="meta-value">
                    Gemini 3.6 Flash
                </div>

            </div>

            <div class="meta-box">

                <div class="meta-label">
                    Scanner Suite
                </div>

                <div class="meta-value">
                    Nmap / Nikto / Nuclei / WhatWeb
                </div>

            </div>

        </div>

    </div>

    <div class="card">

        <div class="report-content">

            $REPORT

        </div>

    </div>

</div>

<div class="footer">

    <strong>RECONFUSION SCANNER</strong>
    <br>

    AI-Assisted Cybersecurity Assessment

    <br><br>

    Generated automatically from authorized security-scanning results.

</div>

</body>

</html>
EOF

success "Professional HTML report created."

# ============================================================
# FINAL SUMMARY
# ============================================================

echo ""
echo "============================================================"
echo -e "${GREEN}             SCAN COMPLETED SUCCESSFULLY${RESET}"
echo "============================================================"

echo ""
echo "Target Folder:"
echo "$SAFE_TARGET/"
echo ""

echo "Generated Files:"
echo ""

echo "  [✓] $NMAP_FILE"
echo "  [✓] $NIKTO_FILE"
echo "  [✓] $NUCLEI_FILE"
echo "  [✓] $WHATWEB_FILE"
echo "  [✓] $COMBINED_FILE"
echo "  [✓] $AI_TXT"
echo "  [✓] $AI_HTML"
echo "  [✓] $GEMINI_JSON"

echo ""
echo "============================================================"
echo -e "${GREEN}RECONFUSION SCANNER FINISHED${RESET}"
echo "============================================================"
echo ""
echo "HTML Report:"
echo "$AI_HTML"
echo ""
