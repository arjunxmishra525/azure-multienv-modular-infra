terraform {
  required_version = ">= 1.6.0"
}

locals {
  normalized_tags = merge(
    {
      Environment        = upper(var.environment)
      Project            = var.project
      Owner              = var.owner
      CostCenter         = var.cost_center
      ManagedBy          = var.managed_by
      DataClassification = var.data_classification
      Architecture       = "MultiRegion-3Tier-HLD"
    },
    var.region_role != "" ? { RegionRole = upper(var.region_role) } : {},
    var.extra_tags
  )
}
