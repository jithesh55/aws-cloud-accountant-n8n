# AWS Billing Comparison Workflow

**Status: ✅ Production Ready** | **Version: v1.1**

---

## 📋 What This Workflow Does

This n8n workflow automatically compares AWS billing data across months, detects cost spikes, performs root cause analysis, and generates comprehensive reports with AI-powered summaries.

**Input:** Month range (e.g., June 2025 → September 2025)  
**Output:** JSON report + Markdown report + AI summary

---

## 🔄 Workflow Step-by-Step

### **Step 1: Trigger & Input Validation**

**Nodes:** `Webhook Trigger` / `Cron Trigger`

**What it does:**
- Receives input: `from_month` and `to_month` (format: YYYY-MM)
- **Webhook**: Manual trigger via API call or CLI script
- **Cron**: Automatic trigger (1st of month, 2 AM) - always last 2 months

**Output:**
```json
{
  "from_month": "2025-06",
  "to_month": "2025-09"
}
```

---

### **Step 2: Date Calculation & Validation**

**Node:** `Calculate Date Range`

**What it does:**
- Validates date formats (YYYY-MM)
- Checks dates are not in the future
- Calculates date ranges for AWS API (first day → last day of each month)
- Determines comparison type: "2-month" or "multi-month" (3+)

**Example Output:**
```json
{
  "from_month": "2025-06",
  "to_month": "2025-09",
  "comparison_type": "multi-month",
  "month_count": 4,
  "date_ranges": [
    {"start": "2025-06-01", "end": "2025-06-30"},
    {"start": "2025-07-01", "end": "2025-07-31"},
    {"start": "2025-08-01", "end": "2025-08-31"},
    {"start": "2025-09-01", "end": "2025-09-30"}
  ]
}
```

---

### **Step 3: Build AWS CLI Commands**

**Node:** `Build AWS Command`

**What it does:**
- Constructs AWS Cost Explorer CLI commands for each month
- Queries daily costs grouped by SERVICE
- Builds single command to fetch all months at once

**Example Command:**
```bash
aws ce get-cost-and-usage \
  --time-period Start=2025-06-01,End=2025-10-01 \
  --granularity DAILY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE
```

---

### **Step 4: Query AWS Cost Explorer**

**Node:** `Execute AWS Query`

**What it does:**
- Executes AWS CLI command
- Fetches raw billing data from AWS
- Returns daily costs broken down by service

**Raw Data Structure:**
```json
{
  "ResultsByTime": [
    {
      "TimePeriod": {"Start": "2025-06-01", "End": "2025-06-02"},
      "Groups": [
        {"Keys": ["Amazon EC2"], "Metrics": {"UnblendedCost": {"Amount": "45.67"}}}
      ],
      "Total": {"UnblendedCost": {"Amount": "125.50"}}
    }
  ]
}
```

---

### **Step 5: Parse & Structure Data**

**Node:** `Parse AWS Response`

**What it does:**
- Parses AWS JSON output
- Organizes data by month and day
- Calculates totals and averages
- Groups costs by service

**Structured Output:**
```json
{
  "2025-06": {
    "total_cost": 164.41,
    "daily_costs": [
      {"date": "2025-06-01", "cost": 5.50},
      {"date": "2025-06-02", "cost": 6.20}
    ],
    "services": {
      "Amazon EC2": 95.37,
      "Amazon RDS": 42.90
    }
  }
}
```

---

### **Step 6: Analyze Costs & Detect Spikes**

**Node:** `Analyze Costs & Detect Spikes`

**What it does:**
- Calculates average daily cost for each month
- Detects spike days (cost >50% above average)
- Computes spike factor (how many times above average)
- Generates service comparison (month-to-month changes)
- Calculates percentage changes

**Spike Detection Logic:**
```javascript
if (daily_cost > average * 1.5) {
  spike_detected = true;
  spike_factor = daily_cost / average; // e.g., 2.3x
}
```

**Analysis Output:**
```json
{
  "summary": {
    "month1_name": "2025-06",
    "month1_total": 164.41,
    "month2_name": "2025-07",
    "month2_total": 286.52,
    "difference": 122.11,
    "percentage_change": 74.27
  },
  "month2_details": {
    "spike_count": 3,
    "spikes": [
      {
        "date": "2025-07-15",
        "cost": 45.67,
        "average": 18.50,
        "spike_factor": 2.47,
        "deviation": 27.17
      }
    ]
  }
}
```

---

### **Step 7: Decision Point - Spikes Detected?**

**Node:** `IF: Has Spikes?`

**What it does:**
- Checks if any spikes were detected
- **If YES**: Proceed to drill-down analysis (Step 8)
- **If NO**: Skip to report generation (Step 10)

---

### **Step 8: Root Cause Analysis (Drill-Down)**

**Node:** `Prepare Drill-Down Queries` → `Execute Drill-Down` → `Parse Drill-Down Results`

**What it does:**
- For each spike day (top 5 max), queries AWS 4 times for different dimensions:
  - **SERVICE**: Which AWS service caused the spike?
  - **REGION**: Which AWS region?
  - **INSTANCE_TYPE**: Which EC2 instance types?
  - **USAGE_TYPE_GROUP**: What type of usage (compute, storage, data transfer)?

**Example Drill-Down Query:**
```bash
aws ce get-cost-and-usage \
  --time-period Start=2025-07-15,End=2025-07-16 \
  --granularity DAILY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE
```

**Drill-Down Output:**
```json
{
  "spike_date": "2025-07-15",
  "root_causes": {
    "SERVICE": [
      {"key": "Amazon RDS", "cost": 35.50},
      {"key": "Amazon EKS", "cost": 8.20}
    ],
    "REGION": [
      {"key": "us-east-1", "cost": 30.00},
      {"key": "ap-south-1", "cost": 10.00}
    ],
    "INSTANCE_TYPE": [
      {"key": "db.r5.large", "cost": 25.00}
    ]
  }
}
```

---

### **Step 9: Generate Recommendations**

**Part of:** `Analyze Costs & Detect Spikes` and `Parse Drill-Down Results`

**What it does:**
- **High Priority**: Cost increase >20% or spikes detected
- **Medium Priority**: Service optimization opportunities
- **Info**: New services detected

**Example Recommendations:**
```json
{
  "recommendations": [
    {
      "priority": "HIGH",
      "category": "cost_increase",
      "message": "Month-over-month cost increased by 74.27% - immediate review recommended",
      "details": "From $164.41 to $286.52"
    },
    {
      "priority": "MEDIUM",
      "category": "service_optimization",
      "message": "Amazon RDS costs increased by $95.37 (788.83%)",
      "suggestion": "Consider Reserved Instances or rightsizing"
    }
  ]
}
```

---

### **Step 10: Generate JSON Report**

**Node:** `Generate JSON Report`

**What it does:**
- Compiles all analysis data into structured JSON
- Includes summary, spike details, service breakdown, recommendations
- Adds multi-month trend data (if 3+ months)
- Generates unique comparison ID and timestamp

**JSON Report Structure:**
```json
{
  "comparison_id": "2025-06_vs_2025-07_1760615106695",
  "comparison_type": "2-month",
  "generated_at": "2025-10-17T10:44:20Z",
  "summary": { ... },
  "month2_details": {
    "spike_count": 3,
    "spikes": [ ... ]
  },
  "service_comparison": [ ... ],
  "recommendations": [ ... ],
  "all_month_analyses": [ ... ]
}
```

---

### **Step 11: AI Summary Generation**

**Nodes:** `Prepare LLM Prompt` → `LLM Summarizer` → `Attach LLM Summary`

**What it does:**

**11a. Prepare LLM Prompt:**
- Formats billing data into a concise prompt
- Filters out tax-related services
- Calculates percentage contributions for spikes
- Adds context about significant changes (>30%)

**11b. LLM Summarizer:**
- Sends prompt to Groq (Llama 3.3 70B)
- AI analyzes cost patterns
- Generates bullet-point summary

**11c. Attach Summary:**
- Adds AI summary to workflow data

**AI Summary Output:**
```json
{
  "llm_summary": "• 🚨 SIGNIFICANT SPIKE: Costs increased 74% from $164 to $286\n• Root Cause: RDS (788% increase, $95) and EKS (364% increase, $43)\n• Recommendations:\n  - Rightsize RDS instances and consider Reserved Instances\n  - Optimize EKS pod scaling and implement cluster autoscaler\n  - Enable cost allocation tags and set budget alerts"
}
```

---

### **Step 12: Generate Markdown Report**

**Node:** `Generate Markdown Content`

**What it does:**
- Creates human-readable Markdown report
- Includes:
  - Executive Summary (with AI summary)
  - Service Breakdown by Month (ALL months for multi-month)
  - Top Service Changes
  - Spike Analysis (ALL months)
  - Daily Cost Timeline
  - Multi-Month Trend Table (if 3+ months)
  - Recommendations

**Markdown Sections:**
```markdown
# AWS Cost Analysis Report

## 📊 Executive Summary
**Period:** 2025-06 vs 2025-07
**Total Cost Change:** +74.27% ($164.41 → $286.52)

### 🤖 AI Summary
• 🚨 SIGNIFICANT SPIKE: Costs increased 74% from $164 to $286
• Root Cause: RDS (788% increase) and EKS (364% increase)
• Recommendations: ...

## 📈 Service Breakdown by Month
### 2025-06 ($164.41)
| Service | Cost | % |
...

## 🚨 Cost Spike Analysis
### 2025-07 - 3 Spike(s)
**Spike Day 1:** 2025-07-15
- Cost: $45.67 (2.47x average)
- Root Cause: Amazon RDS ($35.50)
```

---

### **Step 13: Save Reports to Disk**

**Node:** `Save Both Files`

**What it does:**
- Creates `/tmp/aws-billing-reports/` directory
- Saves JSON report: `2025-06_vs_2025-07_xxx.json`
- Saves Markdown report: `2025-06_vs_2025-07_xxx.md`
- Returns file paths

**Saved Files:**
```
/tmp/aws-billing-reports/
├── 2025-06_vs_2025-07_1760615106695.json
└── 2025-06_vs_2025-07_1760615106695.md
```

---

### **Step 14: Restore Data Context**

**Node:** `Restore Data`

**What it does:**
- After file save operation, the `Execute Command` node overwrites the JSON data
- This node retrieves the original analysis data (including LLM summary)
- Ensures the webhook response has complete data

---

### **Step 15: Build Webhook Response**

**Node:** `Build Webhook Response`

**What it does:**
- Creates final response for API caller
- **Only includes:**
  - AI-powered summary (bullet points)
  - Report file paths (JSON and Markdown)

**Final Webhook Response:**
```json
{
  "summary": "• 🚨 SIGNIFICANT SPIKE: Costs increased 74% from $164 to $286\n• Root Cause: RDS (788% increase, $95) and EKS (364% increase, $43)\n• Recommendations:\n  - Rightsize RDS instances\n  - Optimize EKS pod scaling\n  - Enable cost allocation tags",
  "reports": {
    "json": "/tmp/aws-billing-reports/2025-06_vs_2025-07_xxx.json",
    "markdown": "/tmp/aws-billing-reports/2025-06_vs_2025-07_xxx.md"
  }
}
```

---

### **Step 16: Return Response**

**Node:** `Webhook Response`

**What it does:**
- Returns JSON response to caller
- HTTP 200 status code
- Response appears in CLI script or curl output

---

## 🎯 Key Features

### 1. **Dual Trigger Modes**
- **Manual (Webhook)**: Supports any month range (2-month or multi-month)
- **Automatic (Cron)**: Runs 1st of month at 2 AM, always last 2 months

### 2. **Spike Detection**
- Threshold: >50% above average daily cost
- Calculates spike factor (e.g., 2.3x average)
- Tracks week-by-week patterns

### 3. **Root Cause Analysis**
- 4 dimensions: SERVICE, REGION, INSTANCE_TYPE, USAGE_TYPE_GROUP
- Top 5 contributors per dimension
- Only runs if spikes detected (performance optimization)

### 4. **Multi-Month Support**
- Compares 3+ consecutive months
- Month-by-month progression table
- Shows ALL months in Service Breakdown and Spike Analysis
- Executive Summary compares first vs last month

### 5. **AI-Powered Insights**
- Uses Groq (Llama 3.3 70B) for intelligent summarization
- Filters out tax-related charges
- Identifies significant spikes (>30% change)
- Provides actionable recommendations

### 6. **Smart Recommendations**
- **High Priority**: >20% cost increase or multiple spikes
- **Medium Priority**: Service optimization opportunities
- **Info**: New service alerts

---

## 📊 Data Flow Summary

```
┌─────────────────┐
│ Webhook/Cron    │ ← Input: from_month, to_month
└────────┬────────┘
         ↓
┌─────────────────┐
│ Date Calculator │ ← Validate dates, determine comparison type
└────────┬────────┘
         ↓
┌─────────────────┐
│ AWS Query       │ ← Fetch daily costs grouped by SERVICE
└────────┬────────┘
         ↓
┌─────────────────┐
│ Parse & Analyze │ ← Calculate totals, detect spikes
└────────┬────────┘
         ↓
    ┌────┴────┐
    │ Spikes? │
    └────┬────┘
         ↓
    Yes ↓   No ↓
         ↓      ↓
┌─────────────┐ │
│ Drill-Down  │ │ ← Root cause analysis (4 dimensions)
└──────┬──────┘ │
       ↓        ↓
┌─────────────────┐
│ Generate JSON   │ ← Compile all data
└────────┬────────┘
         ↓
┌─────────────────┐
│ AI Summary      │ ← Groq LLM analysis
└────────┬────────┘
         ↓
┌─────────────────┐
│ Generate MD     │ ← Human-readable report
└────────┬────────┘
         ↓
┌─────────────────┐
│ Save Files      │ ← Write to /tmp/aws-billing-reports/
└────────┬────────┘
         ↓
┌─────────────────┐
│ Build Response  │ ← Summary + file paths
└────────┬────────┘
         ↓
┌─────────────────┐
│ Return JSON     │ ← Webhook response
└─────────────────┘
```

---

## 🚀 Quick Start

See **[SETUP.md](SETUP.md)** for installation and configuration.

### Basic Usage

```bash
# 2-month comparison
./scripts/trigger-comparison.sh --from 2025-08 --to 2025-09

# Multi-month trend (4 months)
./scripts/trigger-comparison.sh --from 2025-06 --to 2025-09
```

**Output:**
```
======================================
📊 AI-Powered Summary
======================================

• 🚨 SIGNIFICANT SPIKE: Costs increased 74% from $164 to $286
• Root Cause: RDS (788% increase, $95) and EKS (364% increase, $43)
• Recommendations:
  - Rightsize RDS instances
  - Optimize EKS pod scaling
  - Enable cost allocation tags

======================================
📁 Generated Reports
======================================
JSON:     /tmp/aws-billing-reports/2025-06_vs_2025-07_xxx.json
Markdown: /tmp/aws-billing-reports/2025-06_vs_2025-07_xxx.md
======================================
```

---

## 📁 Files Generated

### JSON Report
- Structured data for automation/integration
- Complete analysis with all metrics
- Includes `all_month_analyses` array for multi-month

### Markdown Report
- Human-readable format
- Includes tables, charts (text-based), recommendations
- Shows ALL months for multi-month comparisons
- Embedded AI summary

---

## ⚙️ Configuration

### Workflow Location
`/home/jithesh/projects/cloud-accountant/aws-billing-comparison/workflows/billing-comparison-workflow.json`

### Import to n8n
1. Open n8n dashboard
2. Click "Import from File"
3. Select `billing-comparison-workflow.json`
4. Activate workflow

### Environment Variables
- **AWS CLI**: Must be configured with credentials (`aws configure`)
- **Groq API**: Set `GROQ_API_KEY` in n8n credentials

---

## 🔍 Advanced Features

### Multi-Month Trend Analysis
When comparing 3+ months:
- Month-by-month progression table
- Overall trend calculation (increasing/decreasing/stable)
- Cumulative change tracking
- All months shown in Service Breakdown and Spike sections

### Spike Thresholds
- **Detection**: Daily cost >50% above monthly average
- **Significant Change**: >30% month-over-month increase
- **Critical**: 5+ spike days in a month

### Performance Optimization
- Single AWS query for all months (not individual queries)
- Drill-down limited to top 5 spike days
- Drill-down only runs if spikes detected
- Top 5 results per dimension to minimize data transfer

---

## 📚 Additional Documentation

- **[FEATURES.md](FEATURES.md)**: Detailed feature list
- **[SETUP.md](SETUP.md)**: Installation and configuration guide
- **[templates/example-output.md](templates/example-output.md)**: Sample report output

---

## 🎉 Status

✅ **Production Ready**  
✅ **All Features Validated**  
✅ **AI-Powered Insights**  
✅ **Multi-Month Support**  
✅ **Zero Compromises**

*Ready to use immediately!*
