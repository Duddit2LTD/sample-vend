trigger: none

resources:
  - repo: self
  repositories:
  - repository: Pipelines
    type: git
    name: tfmodules\vending
    ref: 'refs/heads/master'

parameters:
- name: environments
  type: object
  default:
${environments}
- name: deploymentAction
  displayName: Deployment Action (Apply/Destroy/Update Configuration)
  type: string
  default: Apply
  values:
  - Apply
  - Destroy
- name: cicdAgent
  displayName: Primary or Secondary (DR)
  type: string
  default: primary
  values:
  - primary
  - secondary
- name: forceUnlockLease
  type: string
  displayName: Force Unlock Lease ID
  default: "None"

extends:
  template: /pipelines/terraform-stages.yml@Pipelines
  parameters:
    deploymentAction: ${{ parameters.deploymentAction }}
    forceUnlockLease: ${{ parameters.forceUnlockLease }}
    variableGroup: vend-global-${{ variables['Build.DefinitionName'] }}
    environments: ${{ parameters.environments }}
