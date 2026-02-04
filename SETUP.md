# Setup Guide - AWS Billing Comparison

Complete installation and configuration guide for the AWS Billing Comparison workflow.

---

## 📋 Prerequisites

### Required
- **n8n** (self-hosted or cloud)
- **AWS Account** with billing data
- **AWS CLI** configured with credentials
- **Bash** (for CLI script)

### Optional
- **jq** (for pretty JSON formatting in CLI)
- **Groq API Key** (for AI summaries)

### EC2 Deployment Prerequisites
- **EC2 Instance** with IAM role attached
- **Docker** installed on the EC2 instance
- **IAM Role** with Cost Explorer permissions (see Step 4 below)

---

## 🔧 Installation

### Step 1: Install n8n

#### Option A: Docker (Recommended)
```bash
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -v ~/.n8n:/home/node/.n8n \
  n8nio/n8n
```

#### Option B: npm
```bash
npm install n8n -g
n8n start
```

#### Option C: n8n Cloud
Sign up at https://n8n.io/cloud

---

### Step 2: Configure AWS CLI

```bash
# Install AWS CLI
pip install awscli

# Configure credentials
aws configure
```

**Required Information:**
- AWS Access Key ID
- AWS Secret Access Key
- Default region (e.g., us-east-1)
- Output format: json

**Verify:**
```bash
aws sts get-caller-identity
aws ce get-cost-and-usage --help
```

---

### Step 3: Enable AWS Cost Explorer

1. Go to AWS Console → Billing
2. Navigate to "Cost Explorer"
3. Click "Enable Cost Explorer"
4. Wait 24 hours for data to populate

---

### Step 4: Set IAM Permissions

Create IAM policy for Cost Explorer access:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ce:GetCostAndUsage",
        "ce:GetCostForecast",
        "ce:GetDimensionValues",
        "ce:GetTags"
      ],
      "Resource": "*"
    }
  ]
}
```

Attach this policy to your IAM user/role.

---

### Step 5: Import Workflow to n8n

1. Open n8n dashboard (http://localhost:5678)
2. Click **"Workflows"** in sidebar
3. Click **"Import from File"**
4. Select: `./workflows/billing-comparison-workflow.json`
5. Click **"Import"**

---

### Step 6: Configure Groq API (Optional but Recommended)

**Why:** For AI-powered summaries

1. Get API key from https://console.groq.com/
2. In n8n, go to **Credentials** → **Add Credential**
3. Select **"Groq API"**
4. Enter your API key
5. Save as `Groq API`

**Alternative:** Remove LLM nodes from workflow if you don't want AI summaries

---

### Step 7: Activate Workflow

1. Open the imported workflow
2. Click **"Active"** toggle (top right)
3. Verify webhook URL appears (e.g., `http://localhost:5678/webhook/billing-comparison`)

---

### Step 8: Make CLI Script Executable

```bash
chmod +x scripts/trigger-comparison.sh
```

---

## 🚀 EC2 Deployment with Docker

### Step 1: Launch EC2 Instance

1. **Launch EC2 Instance** (Amazon Linux 2 or Ubuntu)
2. **Attach IAM Role** with Cost Explorer permissions (see Step 4 above)
3. **Install Docker**:
   ```bash
   # Amazon Linux 2
   sudo yum update -y
   sudo yum install -y docker
   sudo service docker start
   sudo usermod -a -G docker ec2-user
   
   # Ubuntu
   sudo apt update
   sudo apt install -y docker.io
   sudo systemctl start docker
   sudo usermod -aG docker ubuntu
   ```

### Step 2: Build and Run n8n Container

```bash
# Build the custom n8n image with AWS CLI
docker build -t aws-billing-n8n .

# Run the container
docker run -d \
  --name n8n \
  --restart always \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  aws-billing-n8n
```

### Step 3: Verify IAM Role Access

```bash
# Test AWS access from container
docker exec n8n aws sts get-caller-identity

# Test Cost Explorer access
docker exec n8n aws ce get-cost-and-usage \
  --time-period Start=2025-08-01,End=2025-08-02 \
  --granularity DAILY \
  --metrics UnblendedCost
```

### Step 4: Import Workflow and Configure

1. Access n8n at `http://your-ec2-public-ip:5678`
2. Import workflow from `./workflows/billing-comparison-workflow.json`
3. Configure Groq API credentials (if using AI summaries)
4. Activate the workflow

### Step 5: Update CLI Script for EC2

```bash
# Update webhook URL in CLI script
./scripts/trigger-comparison.sh \
  --from 2025-08 --to 2025-09 \
  --webhook-url http://your-ec2-public-ip:5678/webhook/billing-comparison
```

---

## 🧪 Test Installation

### Test 1: Basic Webhook Call

```bash
curl -X POST \
  -H "Content-Type: application/json" \
  -d '{"from_month":"2025-08","to_month":"2025-09"}' \
  http://localhost:5678/webhook/billing-comparison
```

**Expected Output:**
```json
{
  "summary": "• Cost overview...\n• Root cause...\n• Recommendations...",
  "reports": {
    "json": "/tmp/aws-billing-reports/2025-08_vs_2025-09_xxx.json",
    "markdown": "/tmp/aws-billing-reports/2025-08_vs_2025-09_xxx.md"
  }
}
```

---

### Test 2: CLI Script

```bash
./scripts/trigger-comparison.sh --from 2025-08 --to 2025-09
```

**Expected Output:**
```
======================================
AWS Billing Comparison
======================================
From: 2025-08
To:   2025-09
...

✅ Success! Comparison triggered.

======================================
📊 AI-Powered Summary
======================================

• Cost overview...
• Root cause...
• Recommendations...
```

---

### Test 3: Check Generated Files

```bash
ls -lh /tmp/aws-billing-reports/
```

**Expected:**
```
2025-08_vs_2025-09_xxx.json
2025-08_vs_2025-09_xxx.md
```

**View Reports:**
```bash
# JSON report
cat /tmp/aws-billing-reports/2025-08_vs_2025-09_*.json | jq '.'

# Markdown report
cat /tmp/aws-billing-reports/2025-08_vs_2025-09_*.md
```

---

## ⚙️ Configuration Options

### Change Webhook URL

**In n8n:**
1. Open workflow
2. Click "Webhook" node
3. Change "Path" field
4. Save and activate

**In CLI Script:**
```bash
./scripts/trigger-comparison.sh \
  --from 2025-08 --to 2025-09 \
  --webhook-url https://your-n8n.com/webhook/custom-path
```

---

### Change Output Directory

Edit workflow → "Save Both Files" node:

```bash
mkdir -p /your/custom/path && echo '...' > '/your/custom/path/...'
```

---

### Adjust Spike Threshold

Edit workflow → "Analyze Costs & Detect Spikes" node:

```javascript
// Current: 50% above average
if (dailyCost > avgCost * 1.5) {
  spike = true;
}

// Change to 30% above average
if (dailyCost > avgCost * 1.3) {
  spike = true;
}
```

---

### Modify Cron Schedule

Edit workflow → "Cron Trigger" node:

```
# Current: 1st of month at 2 AM
0 2 1 * *

# Change to: Every Monday at 9 AM
0 9 * * 1

# Change to: Every day at midnight
0 0 * * *
```

---

## 🔐 Security Best Practices

### 1. Protect Webhook Endpoint

**Option A: Add API Key**

Edit workflow → "Webhook" node → Add authentication:
```json
{
  "authentication": "headerAuth",
  "headerAuth": {
    "name": "X-API-Key",
    "value": "your-secret-key"
  }
}
```

**Usage:**
```bash
curl -X POST \
  -H "X-API-Key: your-secret-key" \
  -H "Content-Type: application/json" \
  -d '{"from_month":"2025-08","to_month":"2025-09"}' \
  http://localhost:5678/webhook/billing-comparison
```

**Option B: Use n8n Cloud with OAuth**

---

### 2. Secure AWS Credentials

```bash
# Use IAM roles (recommended)
# Or use AWS credentials with least privilege

# Store credentials securely
chmod 600 ~/.aws/credentials
```

---

### 3. Protect Groq API Key

- Store in n8n credentials (encrypted at rest)
- Never commit to git
- Rotate periodically

---

## 🐛 Troubleshooting

### Issue: "AWS CLI not found"

**Solution:**
```bash
# Verify installation
which aws

# If not installed
pip install awscli

# Add to PATH if needed
export PATH=$PATH:~/.local/bin
```

---

### Issue: "Cost Explorer not enabled"

**Error:** `An error occurred (OptInRequired) when calling the GetCostAndUsage operation`

**Solution:**
1. Enable Cost Explorer in AWS Console
2. Wait 24 hours for data to populate

---

### Issue: "Insufficient permissions"

**Error:** `An error occurred (AccessDeniedException)`

**Solution:**
1. Attach Cost Explorer IAM policy (see Step 4)
2. Verify with: `aws ce get-cost-and-usage --time-period Start=2025-01-01,End=2025-01-02 --granularity DAILY --metrics UnblendedCost`

---

### Issue: "No data returned"

**Possible Causes:**
- Date range in the future
- Cost Explorer not enabled
- No AWS usage in that period
- Wrong AWS account/region

**Verify:**
```bash
# Check current billing data
aws ce get-cost-and-usage \
  --time-period Start=2025-08-01,End=2025-08-02 \
  --granularity DAILY \
  --metrics UnblendedCost
```

---

### Issue: "Webhook not responding"

**Solution:**
```bash
# Check n8n is running
curl http://localhost:5678

# Check workflow is active
# Open n8n → Workflows → Verify "Active" toggle

# Check webhook path
# Open workflow → "Webhook" node → Copy path
```

---

### Issue: "LLM summary not available"

**Possible Causes:**
- Groq API key not configured
- Rate limit exceeded
- Network issues

**Solution:**
1. Verify Groq credentials in n8n
2. Check n8n execution logs
3. Test Groq API directly:
```bash
curl https://api.groq.com/openai/v1/chat/completions \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"test"}],"model":"llama-3.3-70b-versatile"}'
```

---

### Issue: "Files not saved"

**Check:**
```bash
# Verify directory exists
ls -la /tmp/aws-billing-reports/

# Check permissions
mkdir -p /tmp/aws-billing-reports
chmod 755 /tmp/aws-billing-reports

# Check n8n can write to /tmp
# (May need to mount volume if using Docker)
```

---

## 🔄 Maintenance

### Update Workflow

1. Export current workflow (backup)
2. Import new version
3. Verify credentials are still linked
4. Test with known data
5. Activate

---

### Monitor Execution

**In n8n:**
1. Go to **Executions** tab
2. View execution history
3. Check for errors
4. View execution time

**Logs:**
```bash
# Docker logs
docker logs n8n

# Self-hosted logs
~/.n8n/logs/
```

---

### Regular Checks

**Monthly:**
- [ ] Verify cron trigger executed
- [ ] Check report quality
- [ ] Review spike detection accuracy

**Quarterly:**
- [ ] Update n8n version
- [ ] Rotate API keys
- [ ] Review IAM permissions

---

## 📊 Performance Tuning

### Reduce Execution Time

1. **Limit drill-down dimensions** (Edit "Prepare Drill-Down Queries"):
   ```javascript
   // Current: 4 dimensions
   const dimensions = ['SERVICE', 'REGION', 'INSTANCE_TYPE', 'USAGE_TYPE_GROUP'];
   
   // Reduce to 2 dimensions
   const dimensions = ['SERVICE', 'REGION'];
   ```

2. **Limit spike analysis** (Already set to top 5):
   ```javascript
   const topSpikes = spikes.slice(0, 5); // Top 5 spike days only
   ```

3. **Use specific date ranges**:
   - Avoid analyzing 6+ months at once
   - Break into smaller comparisons

---

## 🌐 Production Deployment

### Use n8n Cloud

**Pros:**
- No server management
- Automatic updates
- Built-in security
- High availability

**Cons:**
- Monthly cost
- Data stored in cloud

**Setup:**
1. Sign up at https://n8n.io/cloud
2. Import workflow
3. Configure credentials
4. Update webhook URL in CLI script

---

### Self-Hosted on AWS EC2

```bash
# Launch EC2 instance (t3.small or larger)
# Install Docker
# Run n8n container with persistent volume

docker run -d \
  --name n8n \
  --restart always \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  n8nio/n8n

# Setup reverse proxy (nginx)
# Enable HTTPS with Let's Encrypt
```

---

### Self-Hosted on Kubernetes

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: n8n
spec:
  replicas: 1
  selector:
    matchLabels:
      app: n8n
  template:
    metadata:
      labels:
        app: n8n
    spec:
      containers:
      - name: n8n
        image: n8nio/n8n:latest
        ports:
        - containerPort: 5678
        volumeMounts:
        - name: n8n-data
          mountPath: /home/node/.n8n
      volumes:
      - name: n8n-data
        persistentVolumeClaim:
          claimName: n8n-pvc
```

---

## 📞 Support

### Documentation
- **Workflow Details:** [README.md](README.md)
- **Feature List:** [FEATURES.md](FEATURES.md)
- **Example Output:** [templates/example-output.md](templates/example-output.md)

### Common Commands
```bash
# Test AWS access
aws sts get-caller-identity

# Test Cost Explorer
aws ce get-cost-and-usage \
  --time-period Start=2025-08-01,End=2025-08-02 \
  --granularity DAILY \
  --metrics UnblendedCost

# Test n8n webhook
curl http://localhost:5678/webhook/billing-comparison

# View n8n logs
docker logs n8n --tail 100 -f

# Check CLI script
./scripts/trigger-comparison.sh --help
```

---

**Setup Complete! 🎉**

Return to [README.md](README.md) for usage instructions.

