trigger:
  batch: true
  branches:
    include:
    - main

resources:
  repositories:
  - repository: Pipelines
    type: git
    name: ${project}\cicd-subscription
    ref: 'refs/heads/main'

parameters:
- name: workload
  default: ${workload}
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

extends:
  template: /pipelines/terraform-vend.yml@Pipelines
  parameters:
    deploymentAction: $${{ parameters.deploymentAction }}
    project: $${{ replace(variables['System.TeamProject'],' ','-') }}
    workload: $${{ parameters.workload}}
    environments: $${{ parameters.environments }}
