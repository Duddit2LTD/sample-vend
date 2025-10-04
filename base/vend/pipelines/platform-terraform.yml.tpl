trigger:
  batch: true
  branches:
    include:
    - main

parameters:
- name: environments
  type: object
  default:
${environments}

variables:
- name: 
- name: tf_version
  value: "1.5.0"
  readonly: true
- name: tf_input
  value: "$(System.DefaultWorkingDirectory)"
  readonly: true
- name: TF_LOG
  value: ""
  readonly: true


stages:
- stage: validateTerraform
  displayName: "Terraform - Validate"
  jobs:
  - job: "TerraformJobs"
    pool:
      vmimage: "ubuntu-latest"
    displayName: "Terraform > install, init and validate"
    continueOnError: false
    steps:
    - task: JasonBJohnson.azure-pipelines-tasks-terraform.azure-pipelines-tasks-terraform-installer.TerraformInstaller@0
      inputs:
        terraformVersion: "$(tf_version)"
      displayName: "Install > terraform"    
    - task: JasonBJohnson.azure-pipelines-tasks-terraform.azure-pipelines-tasks-terraform-cli.TerraformCLI@0
      condition: succeeded()
      inputs:
        command: "init"
        workingDirectory: $(tf_input)
        backendType: "local"
        ensureBackend: false
      displayName: "Run > terraform init (local bootstrap)"        
    - task: JasonBJohnson.azure-pipelines-tasks-terraform.azure-pipelines-tasks-terraform-cli.TerraformCLI@0
      inputs:
        command: "validate"
        workingDirectory: $(tf_input)
      displayName: "Run > terraform validate"
- stage: "runCheckov"
  displayName: "Checkov - Scan Terraform files"
  dependsOn:
  - validateTerraform
  condition: succeeded()
  jobs:
  - job: "runCheckov"
    pool:
      vmimage: "ubuntu-latest"
    displayName: "Checkov > Pull, run and publish results of Checkov scan"
    steps:
    - bash: |
        docker pull bridgecrew/checkov
      workingDirectory: $(System.DefaultWorkingDirectory)
      displayName: "Pull > bridgecrew/checkov"
    - bash: |
        docker run --volume "$(System.DefaultWorkingDirectory)/modules":/modules --volume $(tf_input):/tf bridgecrew/checkov --directory /tf --output junitxml --soft-fail > $(pwd)/CheckovReport.xml
      workingDirectory: $(System.DefaultWorkingDirectory)
      displayName: "Run > checkov"
    - task: PublishTestResults@2
      displayName: "Publish > Checkov scan results"
      inputs:
        testRunTitle: "Checkov Results"
        failTaskOnFailedTests: false
        testResultsFormat: "JUnit"
        testResultsFiles: "CheckovReport.xml"
        searchFolder: "$(System.DefaultWorkingDirectory)"

- $${{ each env in parameters.environments }}:
  - stage: "Plan$${{ replace(env.name,'-','_') }}"
    displayName: 'Plan > $${{ env.name }}'
    condition: succeeded()
#    variables:
      #- group: $${{ parameters.variableGroupPrefix }}_$${{ env.name }}
    jobs:
    - job: "TerraformJobs"
      pool:
        vmimage: "ubuntu-latest"
      displayName: "Terraform > install, init and plan"
      continueOnError: false
      steps:
        - bash: |
            printenv
          workingDirectory: $(System.DefaultWorkingDirectory)
          displayName: "Env"
          
- $${{ each env in parameters.environments }}:
  - stage: "Apply$${{ replace(env.name,'-','_') }}"
    displayName: 'Apply > $${{ env.name }}'
    condition: and (succeeded(), eq(variables['Build.Reason'], 'PullRequest'))
#    variables:
      #- group: $${{ parameters.variableGroupPrefix }}_$${{ env.name }}
    jobs:
    - job: "TerraformJobs"
      pool:
        vmimage: "ubuntu-latest"
      displayName: "Terraform > install, init and apply"
      continueOnError: false
      steps:
        - bash: |
            printenv
          workingDirectory: $(System.DefaultWorkingDirectory)
          displayName: "Env"    