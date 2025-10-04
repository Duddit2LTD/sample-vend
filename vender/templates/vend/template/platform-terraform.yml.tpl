trigger:
  batch: true
  branches:
    include:
    - main

resources:
  - repo: self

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
  
extends:
  template: /pipelines/terraform-stages.yml
  parameters:
    deploymentAction: $${{ parameters.deploymentAction }}
    project: $${{ replace(variables['System.TeamProject'],' ','-') }}
    workload: $${{ parameters.workload}}
    environments: $${{ parameters.environments }}
