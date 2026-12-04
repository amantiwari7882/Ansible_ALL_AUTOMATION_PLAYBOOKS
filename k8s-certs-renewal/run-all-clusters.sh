#!/bin/bash
# Set project directory
PROJECT_DIR="/home/ansible/aman_playbooks/k8s-certs-renewal"
# Change to project directory
cd "$PROJECT_DIR" || {
   echo "ERROR: Cannot access $PROJECT_DIR"
   exit 1
}
# Explicitly load Ansible configuration
source /opt/ansible311/bin/activate
export ANSIBLE_CONFIG="$PROJECT_DIR/ansible.cfg"
# Explicitly set role path
export ANSIBLE_ROLES_PATH="$PROJECT_DIR/roles"
echo "Working directory: $(pwd)"
echo "Ansible config: $ANSIBLE_CONFIG"
echo "Ansible roles path: $ANSIBLE_ROLES_PATH"

INVENTORY="$PROJECT_DIR/inventory/hosts.yml"
PLAYBOOK="$PROJECT_DIR/playbooks/renew-certs.yml"
LOG_DIR="$PROJECT_DIR/logs"
CLUSTERS=(
   "commondev_in_cluster"
   "commondev_us_cluster"
   "rta_dev_cluster"
   "fas_dev_cluster"
   "main2dev_cluster"
   "cryptouat_cluster"
   "rta_prod_cluster"
   "commonprod_in_cluster"
   "commonprod_us_cluster"
   "fas_prod_cluster"
   "main2prod_cluster"
   "cryptoprod_cluster"
)

mkdir -p "$LOG_DIR"
SUCCESS_COUNT=0
FAILURE_COUNT=0
echo "================================================"
echo "KUBERNETES CERTIFICATE RENEWAL"
echo "Started: $(date)"
echo "================================================"
for CLUSTER in "${CLUSTERS[@]}"
do
   echo
   echo "Processing cluster: $CLUSTER"
   LOG_FILE="$LOG_DIR/${CLUSTER}_$(date +%Y%m%d_%H%M%S).log"
   if ansible-playbook \
       -i "$INVENTORY" \
       "$PLAYBOOK" \
       -e "target_cluster=$CLUSTER" \
> "$LOG_FILE" 2>&1
   then
       echo "SUCCESS: $CLUSTER"
       ((SUCCESS_COUNT++))
   else
       echo "FAILED: $CLUSTER"
       echo "Check log: $LOG_FILE"
       ((FAILURE_COUNT++))
   fi
done
echo
echo "================================================"
echo "FINAL EXECUTION SUMMARY"
echo "Successful clusters : $SUCCESS_COUNT"
echo "Failed clusters     : $FAILURE_COUNT"
echo "Completed: $(date)"
echo "================================================"
if [ "$FAILURE_COUNT" -gt 0 ]; then
   exit 1
fi
