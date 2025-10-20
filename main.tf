# Create esaclation Chain
resource "logicmonitor_escalation_chain" "client_critical_alerts" {
  name        = "Client Critical - ACME Corp"
  description = "Critical alert escalation for ACME Corp"

  enable_throttling   = true
  throttling_alerts   = 10
  throttling_period   = 15

  destinations = [{
    type = "timebased"

    period = [{
      week_days     = [1, 2, 3, 4, 5]
      timezone      = "Australia/Sydney"
      start_minutes = 480
      end_minutes   = 1080
    }]

    stages = [
      [{
        type    = "admin"
        addr    = "john.smith@acmecorp.com"
        method  = "email"
        contact = ""
      }, {
        type    = "admin"
        addr    = "john.smith@acmecorp.com"
        method  = "sms"
        contact = "+61412345678"
      }],
      [{
        type    = "admin"
        addr    = "jane.doe@acmecorp.com"
        method  = "voice"
        contact = "+61487654321"
      }]
    ]
  }]
}

# Create an alert rule for any device in Client_A directory specifically for CPUBusyPercent Alerts
resource "logicmonitor_alert_rule" "cpu_critical_client_a" {
  name                = "CPU Critical - Client A"
  priority            = 1000

  datasource = "CPU-"
  datapoint  = "CPUBusyPercent"
  instance   = "*"
  level_str  = "Critical"

  device_groups = ["Clients/Client_A"]
  devices       = ["*"]

  escalating_chain_id = logicmonitor_escalation_chain.client_critical_alerts.id
  escalation_interval = 15
}

# Create an alert rule for any device in Client_B directory specifically for MemoryUsedPercent Alerts
resource "logicmonitor_alert_rule" "memory_critical_client_b" {
  name                = "Memory Critical - Client B"
  priority            = 1010

  datasource = "Memory-"
  datapoint  = "MemoryUsedPercent"
  instance   = "*"
  level_str  = "Critical"

  device_groups = ["Clients/Client_B"]
  devices       = ["*"]

  escalating_chain_id = logicmonitor_escalation_chain.client_critical_alerts.id
  escalation_interval = 15
}