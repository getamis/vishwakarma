variable "name" {
  description = " (Required) Name of the cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "Desired Kubernetes version."
  type        = string
  default     = "v1.31.1"
}

variable "binaries" {
  description = "Desired binaries(cni_plugin) url and checksum."
  type = map(object({
    source   = string
    checksum = string
  }))
  default = {}
}

variable "containers" {
  description = "Desired containers(kube-apiserver, kube-controller-manager, cfssl, coredns, and so on) repo and tag."
  type = map(object({
    repo = string
    tag  = string
  }))
  default = {}
}

variable "service_network_cidr" {
  description = "The kubernetes service ip range"
  type        = string
}

variable "network_plugin" {
  description = "Desired network plugin which is use for Kubernetes cluster. e.g. 'flannel', 'amazon-vpc', 'cilium-vxlan'"
  type        = string
  default     = "amazon-vpc"
}

variable "cloud_provider" {
  description = "The cloud provider configuration."
  type        = string
  default     = "aws"
}

variable "kubelet_config" {
  description = "The configuration of kubelet. The variables need to follow https://github.com/kubernetes/kubernetes/blob/master/staging/src/k8s.io/kubelet/config/v1beta1/types.go. Do not use underline."
  default     = {}
}

variable "kubelet_flags" {
  description = "The flags of kubelet. The variables need to follow https://kubernetes.io/docs/reference/command-line-tools-reference/kubelet/. Do not use underline."
  type        = map(string)
  default     = {}
}

variable "kubelet_node_labels" {
  description = "Labels to add when registering the node in the cluster. Labels must be key=value pairs."
  type        = list(string)
  default     = []
}

variable "kubelet_node_taints" {
  description = "Register the node with the given list of taints (\"<key>=<value>:<effect>\")."
  type        = list(string)
  default     = []
}

variable "reboot_strategy" {
  description = "CoreOS reboot strategies on updates, two option here: etcd-lock or off"
  type        = string
  default     = "off"
}

variable "extra_ignition_file_ids" {
  description = "Additional ignition file IDs. See https://www.terraform.io/docs/providers/ignition/d/file.html for more details."
  type        = list(string)
  default     = []
}

variable "extra_ignition_systemd_unit_ids" {
  description = "Additional ignition systemd unit IDs. See https://www.terraform.io/docs/providers/ignition/d/systemd_unit.html for more details."
  type        = list(string)
  default     = []
}

// -----------------------------------------
// AWS-related Variables
// -----------------------------------------

variable "role_name" {
  description = "The Amazon Resource Name of the IAM role that provides permissions for the Kubernetes control plane to make calls to AWS API operations on your behalf."
  type        = string
  default     = ""
}

variable "security_group_ids" {
  description = <<EOF
    List of security group IDs for the cross-account elastic network interfaces
    to use to allow communication between your worker nodes and the Kubernetes control plane.
EOF
  type        = list(string)
  default     = []
}

variable "subnet_ids" {
  description = <<EOF
    List of subnet IDs. Must be in at least two different availability zones.
    Cross-account elastic network interfaces will be created in these subnets to allow
    communication between your worker nodes and the Kubernetes control plane.
EOF
  type        = list(string)
  default     = []
}

variable "enable_eni_prefix" {
  description = "(Optional) assign prefix to AWS EC2 network interface"
  type        = bool
  default     = true
}

variable "enable_asg_life_cycle" {
  description = "(Optional) enable ASG life cycle hook or not"
  type        = bool
  default     = true
}

variable "max_pods" {
  description = "(Optional) the max pod number in the node when enable eni prefix"
  type        = string
  default     = "110"
}

variable "instance_config" {
  description = "Desired worker nodes configuration."
  type = object({
    count            = number
    max_count        = number
    name             = string
    image_id         = string
    ec2_type         = list(string)
    root_volume_iops = number
    root_volume_size = number
    root_volume_type = string

    default_cooldown          = number
    health_check_grace_period = number

    suspended_processes = list(string)

    instance_refresh       = bool
    instance_warmup        = number
    min_healthy_percentage = number

    capacity_rebalance                       = bool
    on_demand_base_capacity                  = number
    on_demand_percentage_above_base_capacity = number
    spot_instance_pools                      = number
    spot_allocation_strategy                 = string
  })
}

variable "asg_warm_pool" {
  description = "Warm pool arguments of Auto Scaling group."
  type = object({
    enabled                     = bool
    min_size                    = number
    reuse_on_scale_in           = bool
    max_group_prepared_capacity = number
  })
  default = {
    enabled                     = false
    min_size                    = 1
    reuse_on_scale_in           = false
    max_group_prepared_capacity = 1
  }
}

variable "instance_spot_max_price" {
  type        = string
  default     = ""
  description = "Desired worker nodes spot maximum price, default is the on-demand price."
}

variable "enable_autoscaler" {
  description = "Enable to add autoscaler tag or not"
  type        = string
  default     = "false"
}

variable "enable_node_termination_handler" {
  description = "Enable to add aws-node-termination-handler tag or not"
  type        = string
  default     = "false"
}

variable "ssh_key" {
  description = "The key name that should be used for the instance."
  type        = string
  default     = ""
}

variable "s3_bucket" {
  description = <<EOF
    Unique name under which the Amazon S3 bucket will be created. Bucket name must start with a lower case name and is limited to 63 characters.
    If name is not provided the installer will construct the name using "name" and current AWS region.
EOF
  type        = string
  default     = ""
}

variable "s3_object" {
  type    = string
  default = "admin.conf"
}

variable "debug_mode" {
  description = "Enable the functionailty for trouble shooting, e.g. sshd"
  type        = bool
  default     = false
}

variable "metadata_options" {
  description = "EC2 instance metadata (IMDS) options. Null leaves the launch settings unchanged."
  type = object({
    http_tokens                 = string # optional or required (IMDSv2 only)
    http_endpoint               = optional(string, "enabled")
    http_put_response_hop_limit = optional(number, 1)
  })
  default = null

  validation {
    condition     = var.metadata_options == null ? true : contains(["optional", "required"], var.metadata_options.http_tokens)
    error_message = "metadata_options.http_tokens must be \"optional\" or \"required\"."
  }
}

variable "extra_tags" {
  description = "Extra AWS tags to be applied to created resources."
  type        = map(string)
  default     = {}
}

variable "extra_asg_tags" {
  description = "Extra AWS tags to be applied to K8s worker group auto scaling group."
  type        = map(string)
  default     = {}
}

variable "enable_extra_sg" {
  description = "Enable extra security group for worker group."
  type        = bool
  default     = false
}

variable "log_level" {
  description = "Log level and verbosity of each components"
  type = object({
    containerd       = optional(string, "info")    # trace, debug, info, warn, error, fatal, panic
    docker           = optional(string, "info")    # debug, info, warn, error, fatal
    kubelet          = optional(string, "2")       # 2: Info, 3: Extended Info, 4: Debug, 5: Trace
    systemd_networkd = optional(string, "warning") # emerg, alert, crit, err, warning, notice, info, debug
  })
  default = {
    containerd       = "info"    # trace, debug, info, warn, error, fatal, panic
    docker           = "info"    # debug, info, warn, error, fatal
    kubelet          = "2"       # 2: Info, 3: Extended Info, 4: Debug, 5: Trace
    systemd_networkd = "warning" # emerg, alert, crit, err, warning, notice, info, debug
  }
}