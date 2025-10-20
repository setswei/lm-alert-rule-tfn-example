# LogicMonitor Alert Rules with Terraform

This repository contains example Terraform configurations for managing LogicMonitor escalation chains and alert rules, as referenced in the **LogicMonitor Community MVP Program blog post**: *"Taming the Alert Chaos: Managing LogicMonitor Escalation Chains and Alert Rules with Terraform"*.

## Overview

This project demonstrates a **foundational approach** to managing LogicMonitor configurations as Infrastructure as Code (IaC). It provides:

- ✅ **Version Control**: Track all changes to alert configurations
- ✅ **Consistency**: Standardised patterns across environments
- ✅ **Validation**: Automated tests to prevent configuration conflicts
- ✅ **Collaboration**: Peer review through merge requests

## Project Structure

```
├── main.tf              # Terraform configuration for escalation chains and alert rules
├── provider.tf          # LogicMonitor provider configuration
├── test/
│   └── check_priorities.py  # Python script to validate alert rule priorities
└── README.md           # This file
```

## Prerequisites

- Terraform >= 1.0
- LogicMonitor account with API access
- Python 3.x (for validation scripts)

## Getting Started

### 1. Configure LogicMonitor Provider

Set your LogicMonitor credentials as environment variables:

```bash
export LM_API_ID="your_api_id"
export LM_API_KEY="your_api_key"
export LM_COMPANY="your_company_name"
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Plan and Apply

Review the planned changes:
```bash
terraform plan
```

Apply the configuration:
```bash
terraform apply
```

## Validation and Testing

### Priority Conflict Detection

Before applying changes, run the priority validation script to ensure no duplicate alert rule priorities:

```bash
# From project root
python3 test/check_priorities.py

# Or from test directory
cd test
python3 check_priorities.py
```

**Example output:**
```
Checking priorities in ../main.tf...
Found 2 alert rules
OK: Priority 1000 - cpu_critical_client_a
OK: Priority 1010 - memory_critical_client_b

✅ All priorities are unique!
```

**If duplicates are found:**
```
ERROR: Duplicate priority 1000 found in rules: cpu_critical_client_a, memory_critical_client_b
❌ Duplicate priorities found!
```

### CI/CD Integration

Add this validation to your CI/CD pipeline to prevent problematic configurations from reaching production:

```yaml
# Example GitHub Actions step
- name: Validate Alert Rule Priorities
  run: python3 test/check_priorities.py
```

## Configuration Examples

### Escalation Chain with Email, SMS, and Voice

```hcl
resource "logicmonitor_escalation_chain" "client_critical_alerts" {
  name        = "Client Critical - ACME Corp"
  description = "Critical alert escalation for ACME Corp"
  
  enable_throttling   = true
  throttling_alerts   = 10
  throttling_period   = 15
  
  destinations = [{
    type = "timebased"
    
    period = [{
      week_days     = [1, 2, 3, 4, 5]  # Monday-Friday
      timezone      = "Australia/Sydney"
      start_minutes = 480              # 8:00 AM
      end_minutes   = 1080             # 6:00 PM
    }]
    
    stages = [
      # Stage 1: Email + SMS
      [{
        type    = "admin"
        method  = "email"
        addr    = "admin@company.com"
        contact = ""
      }, {
        type    = "admin"
        method  = "sms"
        addr    = "admin@company.com"
        contact = "+61412345678"
      }],
      # Stage 2: Voice escalation
      [{
        type    = "admin"
        method  = "voice"
        addr    = "admin@company.com"
        contact = "+61412345678"
      }]
    ]
  }]
}
```

### Alert Rule Configuration

```hcl
resource "logicmonitor_alert_rule" "cpu_critical" {
  name                          = "CPU Critical Alert"
  datapoint                     = "*"
  datasource                    = "*"
  instance                      = "*"
  devices                       = []
  device_groups                 = ["Production/*"]
  priority                      = 1000
  escalating_chain_id           = logicmonitor_escalation_chain.client_critical_alerts.id
  escalation_interval           = 0
  level_str                     = "Critical"
  send_anomaly_suppressed_alert = false
  suppress_alert_ack_sdt        = false
  suppress_alert_clear          = false
  resource_properties           = []
}
```

## Best Practices

### Priority Management
- Use increments of 10 between priorities (1000, 1010, 1020...)
- Reserve priority ranges for different environments:
  - 1000-1999: Production critical alerts
  - 2000-2999: Production warning alerts
  - 3000-3999: Development/staging alerts

### Naming Conventions
- **Escalation Chains**: `"[Client/Environment] - [Severity] - [Description]"`
- **Alert Rules**: `"[Metric] [Severity] - [Target]"`

### Version Control Workflow
1. Create feature branch for changes
2. Run validation scripts locally
3. Submit merge request
4. Peer review configuration changes
5. Automated validation in CI/CD
6. Merge to main branch
7. Deploy to production

## Extending This Foundation

This example provides a starting point for larger implementations. Consider extending with:

- **Modules**: Create reusable Terraform modules for common patterns
- **Multiple Environments**: Separate configurations for dev/staging/prod
- **Advanced Validation**: Additional tests for datasource names, device group existence
- **Dashboard Management**: Terraform configurations for LogicMonitor dashboards
- **User Management**: Automated user and role provisioning

## Contributing

This is a foundational example. Contributions and improvements are welcome:

1. Fork the repository
2. Create a feature branch
3. Run validation tests
4. Submit a pull request

## Related Resources

- [LogicMonitor Terraform Provider Documentation](https://registry.terraform.io/providers/logicmonitor/logicmonitor/latest/docs)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)

---
