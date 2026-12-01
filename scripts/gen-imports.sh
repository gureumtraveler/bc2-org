#!/bin/bash
# 콘솔·CLI로 만든 리소스를 import 블록으로 만든다
set -e
A="command aws"
ROOT=$($A organizations list-roots --query 'Roots[0].Id' --output text)
SSO=$($A sso-admin list-instances --query 'Instances[0].InstanceArn' --output text)
IDS=$($A sso-admin list-instances --query 'Instances[0].IdentityStoreId' --output text)
slug(){ echo "$1" | tr 'A-Z-' 'a-z_'; }
imp(){ printf 'import {\n  to = %s\n  id = "%s"\n}\n\n' "$1" "$2"; }
{
for ou in Workloads Policy-Staging Suspended Security Sandbox; do
  id=$($A organizations list-organizational-units-for-parent --parent-id $ROOT --query "OrganizationalUnits[?Name=='$ou'].Id" --output text)
  imp "aws_organizations_organizational_unit.$(slug $ou)" "$id"
done
for t in SERVICE_CONTROL_POLICY TAG_POLICY RESOURCE_CONTROL_POLICY DECLARATIVE_POLICY_EC2; do
  for row in $($A organizations list-policies --filter $t --query "Policies[?starts_with(Name,'bc2-')].[Id,Name]" --output text | tr '\t' ','); do
    pid=${row%%,*}; name=${row#*,}; r=$(slug ${name#bc2-})
    imp "aws_organizations_policy.$r" "$pid"
    for tgt in $($A organizations list-targets-for-policy --policy-id $pid --query 'Targets[].TargetId' --output text); do
      imp "aws_organizations_policy_attachment.${r}_workloads" "$tgt:$pid"
    done
  done
done
for ps in $($A sso-admin list-permission-sets --instance-arn $SSO --query 'PermissionSets[]' --output text); do
  n=$($A sso-admin describe-permission-set --instance-arn $SSO --permission-set-arn $ps --query PermissionSet.Name --output text)
  case $n in BC2-*) ;; *) continue;; esac
  r=$(slug $n)
  imp "aws_ssoadmin_permission_set.$r" "$ps,$SSO"
  for mp in $($A sso-admin list-managed-policies-in-permission-set --instance-arn $SSO --permission-set-arn $ps --query 'AttachedManagedPolicies[].Arn' --output text); do
    imp "aws_ssoadmin_managed_policy_attachment.$r" "$mp,$ps,$SSO"
  done
  for acct in $($A sso-admin list-accounts-for-provisioned-permission-set --instance-arn $SSO --permission-set-arn $ps --query 'AccountIds[]' --output text); do
    for gid in $($A sso-admin list-account-assignments --instance-arn $SSO --account-id $acct --permission-set-arn $ps --query "AccountAssignments[?PrincipalType=='GROUP'].PrincipalId" --output text); do
      imp "aws_ssoadmin_account_assignment.${r}_${acct: -4}" "$gid,GROUP,$acct,AWS_ACCOUNT,$ps,$SSO"
    done
  done
done
for g in BC2-Admins BC2-ReadOnly BC2-Billing; do
  gid=$($A identitystore get-group-id --identity-store-id $IDS --alternate-identifier "{\"UniqueAttribute\":{\"AttributePath\":\"displayName\",\"AttributeValue\":\"$g\"}}" --query GroupId --output text)
  imp "aws_identitystore_group.$(slug $g)" "$IDS/$gid"
done
LZ=$($A controltower list-landing-zones --query 'landingZones[0].arn' --output text)
imp "aws_controltower_landing_zone.this" "${LZ##*/}"
} > imports.tf
grep -c '^import' imports.tf
