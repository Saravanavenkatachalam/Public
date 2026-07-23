# Install the Az module if not already installed
# Install-Module -Name Az

# Connect to Azure with your credentials
Connect-AzAccount

# Get all activated subscriptions
$subscriptions = Get-AzSubscription | Where-Object { $_.State -eq 'Enabled' }

# Create an array to store all resources
$allResources = @()

# Loop through each subscription
foreach ($subscription in $subscriptions) {
    # Select the current subscription
    Set-AzContext -Subscription $subscription.Id

    # Get all resource groups in the current subscription
    $resourceGroups = Get-AzResourceGroup

    # Loop through each resource group
    foreach ($rg in $resourceGroups) {
        # Get all resources in the current resource group
        $resources = Get-AzResource -ResourceGroupName $rg.ResourceGroupName
        
        # Check if the resource group is empty
        if ($resources.Count -eq 0) {
            # If the resource group is empty, add a row with the resource group name and a note
            $emptyResourceRow = [PSCustomObject]@{
                "ResourceGroupName" = $rg.ResourceGroupName
                "ResourceName" = "No resources are available"
                "SubscriptionName" = $subscription.Name
                "Location" = $rg.Location
                "ResourceType" = "N/A"
                "ResourceId" = "N/A"
                "Tags" = "N/A"
            }
            $allResources += $emptyResourceRow
        } else {
            # If the resource group is not empty, loop through each resource
            foreach ($resource in $resources) {
                # Add a row for each resource
                $resourceRow = [PSCustomObject]@{
                    "ResourceGroupName" = $rg.ResourceGroupName
                    "ResourceName" = $resource.Name
                    "SubscriptionName" = $subscription.Name
                    "Location" = $resource.Location
                    "ResourceType" = $resource.Type
                    "ResourceId" = $resource.ResourceId
                    "Tags" = ($resource.Tags | ConvertTo-Json -Compress)
                }
                $allResources += $resourceRow
            }
        }
    }
}

# Export all resources to CSV
$allResources | Export-Csv -Path ".\AZResources.csv" -NoTypeInformation

# Disconnect from Azure
Disconnect-AzAccount
