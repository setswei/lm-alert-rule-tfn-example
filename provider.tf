# Configure the LogicMonitor provider for production
provider "logicmonitor" {
  # These should be set via environment variables:
  # LM_API_ID, LM_API_KEY, LM_COMPANY
}

terraform {
  required_version = ">= 1.0"

  required_providers {
    logicmonitor = {
      source  = "logicmonitor/logicmonitor"
      version = "~> 2.0"
    }
  }
}