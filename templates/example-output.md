# Example Report Output

This is an example of what the generated Markdown report looks like.

---

# AWS Billing Comparison Report

**Period:** 2025-08 vs 2025-09  
**Generated:** October 15, 2025 10:30:45 AM  
**Report ID:** 2025-08_vs_2025-09_1729000000000  

---

## Executive Summary

| Metric | 2025-08 | 2025-09 | Change |
|--------|---------|---------|--------|
| **Total Cost** | $1,234.56 | $1,456.78 | 📈 $222.22 (+18.0%) |
| **Avg Daily Cost** | $39.82 | $48.56 | $8.74 |
| **Spike Days** | 2 | 4 | ⚠️ |

> ⚠️ **Alert:** Cost increased by +18.0% ($222.22)

---

## Top Service Changes

| Service | 2025-08 | 2025-09 | Change | % Change |
|---------|---------|---------|--------|----------|
| Amazon Elastic Compute Cloud - Compute | $456.78 | $678.90 | 📈 $222.12 | +48.6% |
| Amazon Simple Storage Service | $234.56 | $245.67 | 📈 $11.11 | +4.7% |
| Amazon Relational Database Service | $123.45 | $156.78 | 📈 $33.33 | +27.0% |
| AWS Lambda | $89.12 | $78.34 | 📉 $10.78 | -12.1% |
| Amazon CloudFront | $67.89 | $89.01 | 📈 $21.12 | +31.1% |

---

## 🚨 Cost Spike Analysis - 2025-09

Detected **4** spike day(s) with costs >50% above average.

### Spike on 2025-09-15 (Week 3)

- **Cost:** $87.50 (1.94x average)
- **Deviation:** $42.50 above baseline
- **Deviation %:** 94.3%

**Root Cause Analysis:**

**Top Services:**
- Amazon Elastic Compute Cloud - Compute: $65.00
- Amazon Simple Storage Service: $15.00
- AWS Lambda: $5.50

**Top Regions:**
- us-east-1: $70.00
- us-west-2: $12.00
- eu-west-1: $5.50

**Top Instance Types:**
- t3.xlarge: $45.00
- t3.large: $20.00

**Top Usage Types:**
- EC2: Running Hours: $55.00
- EC2: EBS Storage: $10.00

---

### Spike on 2025-09-16 (Week 3)

- **Cost:** $92.30 (2.05x average)
- **Deviation:** $47.30 above baseline
- **Deviation %:** 105.1%

**Root Cause Analysis:**

**Top Services:**
- Amazon Elastic Compute Cloud - Compute: $70.00
- Amazon Relational Database Service: $18.00
- Amazon Simple Storage Service: $4.30

**Top Regions:**
- us-east-1: $75.00
- us-west-2: $15.00
- ap-southeast-1: $2.30

**Top Instance Types:**
- t3.xlarge: $50.00
- m5.2xlarge: $20.00

**Top Usage Types:**
- EC2: Running Hours: $60.00
- RDS: Running Hours: $18.00
- EC2: Data Transfer: $10.00

---

### Spike on 2025-09-22 (Week 4)

- **Cost:** $78.45 (1.74x average)
- **Deviation:** $33.45 above baseline
- **Deviation %:** 74.2%

**Root Cause Analysis:**

**Top Services:**
- Amazon Elastic Compute Cloud - Compute: $55.00
- AWS Lambda: $15.00
- Amazon Simple Storage Service: $8.45

**Top Regions:**
- us-east-1: $60.00
- us-west-2: $15.00
- eu-west-1: $3.45

**Top Instance Types:**
- t3.large: $35.00
- t3.medium: $20.00

**Top Usage Types:**
- EC2: Running Hours: $45.00
- Lambda: Invocations: $15.00
- EC2: EBS Storage: $10.00

---

### Spike on 2025-09-23 (Week 4)

- **Cost:** $82.10 (1.82x average)
- **Deviation:** $37.10 above baseline
- **Deviation %:** 82.4%

**Root Cause Analysis:**

**Top Services:**
- Amazon Elastic Compute Cloud - Compute: $58.00
- Amazon CloudFront: $18.00
- AWS Lambda: $6.10

**Top Regions:**
- us-east-1: $65.00
- us-west-2: $12.00
- eu-central-1: $5.10

**Top Instance Types:**
- t3.large: $40.00
- t3.xlarge: $18.00

**Top Usage Types:**
- EC2: Running Hours: $50.00
- CloudFront: Data Transfer: $18.00
- EC2: Data Transfer: $8.00

---

## 💡 Recommendations

### High Priority

- 🔴 **cost_increase:** Significant cost increase of 18.0% detected. Review top services for optimization opportunities.
- 🔴 **spike_detected:** 4 cost spike(s) detected in 2025-09. Investigate root causes to prevent recurrence.

### Medium Priority

- 🟡 **service_optimization:** Amazon Elastic Compute Cloud - Compute increased by 48.6% ($222.12). Consider rightsizing or implementing cost controls.
- 🟡 **service_optimization:** Amazon CloudFront increased by 31.1% ($21.12). Consider rightsizing or implementing cost controls.
- 🟡 **service_optimization:** Amazon Relational Database Service increased by 27.0% ($33.33). Consider rightsizing or implementing cost controls.

### Information

- 🔵 **pattern_detected:** Spikes concentrated in Week 3-4. Consider reviewing workload patterns during this period.

---

## Daily Cost Timeline - 2025-09

| Date | Cost | Week | Status |
|------|------|------|--------|
| 2025-09-01 | $45.23 | Week 1 | ✅ |
| 2025-09-02 | $42.15 | Week 1 | ✅ |
| 2025-09-03 | $44.67 | Week 1 | ✅ |
| 2025-09-04 | $46.89 | Week 1 | ✅ |
| 2025-09-05 | $43.21 | Week 1 | ✅ |
| 2025-09-06 | $41.56 | Week 1 | ✅ |
| 2025-09-07 | $45.78 | Week 1 | ✅ |
| 2025-09-08 | $47.23 | Week 2 | ✅ |
| 2025-09-09 | $48.91 | Week 2 | ✅ |
| 2025-09-10 | $46.34 | Week 2 | ✅ |
| 2025-09-11 | $44.56 | Week 2 | ✅ |
| 2025-09-12 | $47.89 | Week 2 | ✅ |
| 2025-09-13 | $49.12 | Week 2 | ✅ |
| 2025-09-14 | $50.45 | Week 2 | ✅ |
| 2025-09-15 | $87.50 | Week 3 | 🚨 SPIKE |
| 2025-09-16 | $92.30 | Week 3 | 🚨 SPIKE |
| 2025-09-17 | $51.23 | Week 3 | ✅ |
| 2025-09-18 | $48.67 | Week 3 | ✅ |
| 2025-09-19 | $46.12 | Week 3 | ✅ |
| 2025-09-20 | $49.89 | Week 3 | ✅ |
| 2025-09-21 | $47.34 | Week 3 | ✅ |
| 2025-09-22 | $78.45 | Week 4 | 🚨 SPIKE |
| 2025-09-23 | $82.10 | Week 4 | 🚨 SPIKE |
| 2025-09-24 | $50.67 | Week 4 | ✅ |
| 2025-09-25 | $48.23 | Week 4 | ✅ |
| 2025-09-26 | $46.78 | Week 4 | ✅ |
| 2025-09-27 | $45.12 | Week 4 | ✅ |
| 2025-09-28 | $47.89 | Week 4 | ✅ |
| 2025-09-29 | $49.34 | Week 5 | ✅ |
| 2025-09-30 | $48.56 | Week 5 | ✅ |

---

*Report generated by AWS Billing Comparison System*

---

# Example JSON Report Structure

```json
{
  "report_metadata": {
    "report_id": "2025-08_vs_2025-09_1729000000000",
    "report_type": "billing_comparison",
    "generated_at": "2025-10-15T10:30:45.000Z",
    "trigger_type": "manual",
    "comparison_period": "2025-08 vs 2025-09"
  },
  "summary": {
    "month1_name": "2025-08",
    "month1_total": 1234.56,
    "month1_avg_daily": 39.82,
    "month2_name": "2025-09",
    "month2_total": 1456.78,
    "month2_avg_daily": 48.56,
    "difference": 222.22,
    "percentage_change": 18.0,
    "trend": "increase"
  },
  "month1_analysis": {
    "name": "2025-08",
    "total_cost": 1234.56,
    "average_daily_cost": 39.82,
    "top_services": [
      {
        "service": "Amazon Elastic Compute Cloud - Compute",
        "total_cost": 456.78,
        "percentage": 37.0
      },
      {
        "service": "Amazon Simple Storage Service",
        "total_cost": 234.56,
        "percentage": 19.0
      }
    ],
    "spike_count": 2,
    "spikes": []
  },
  "month2_analysis": {
    "name": "2025-09",
    "total_cost": 1456.78,
    "average_daily_cost": 48.56,
    "top_services": [
      {
        "service": "Amazon Elastic Compute Cloud - Compute",
        "total_cost": 678.90,
        "percentage": 46.6
      },
      {
        "service": "Amazon Simple Storage Service",
        "total_cost": 245.67,
        "percentage": 16.9
      }
    ],
    "spike_count": 4,
    "spikes": [
      {
        "date": "2025-09-15",
        "week": 3,
        "cost": 87.50,
        "average": 45.00,
        "spike_factor": 1.94,
        "deviation": 42.50,
        "deviation_percentage": 94.3,
        "root_causes": {
          "SERVICE": [
            {
              "key": "Amazon Elastic Compute Cloud - Compute",
              "cost": 65.00
            },
            {
              "key": "Amazon Simple Storage Service",
              "cost": 15.00
            }
          ],
          "REGION": [
            {
              "key": "us-east-1",
              "cost": 70.00
            },
            {
              "key": "us-west-2",
              "cost": 12.00
            }
          ],
          "INSTANCE_TYPE": [
            {
              "key": "t3.xlarge",
              "cost": 45.00
            },
            {
              "key": "t3.large",
              "cost": 20.00
            }
          ],
          "USAGE_TYPE_GROUP": [
            {
              "key": "EC2: Running Hours",
              "cost": 55.00
            },
            {
              "key": "EC2: EBS Storage",
              "cost": 10.00
            }
          ]
        }
      }
    ]
  },
  "service_comparison": [
    {
      "service": "Amazon Elastic Compute Cloud - Compute",
      "month1_cost": 456.78,
      "month2_cost": 678.90,
      "difference": 222.12,
      "percentage_change": 48.6
    },
    {
      "service": "Amazon Relational Database Service",
      "month1_cost": 123.45,
      "month2_cost": 156.78,
      "difference": 33.33,
      "percentage_change": 27.0
    }
  ],
  "recommendations": [
    {
      "priority": "high",
      "category": "cost_increase",
      "message": "Significant cost increase of 18.0% detected. Review top services for optimization opportunities."
    },
    {
      "priority": "high",
      "category": "spike_detected",
      "message": "4 cost spike(s) detected in 2025-09. Investigate root causes to prevent recurrence."
    },
    {
      "priority": "medium",
      "category": "service_optimization",
      "message": "Amazon Elastic Compute Cloud - Compute increased by 48.6% ($222.12). Consider rightsizing or implementing cost controls."
    }
  ]
}
```

