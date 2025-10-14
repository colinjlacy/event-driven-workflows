# Event-Driven Workflows

1. Create the managed cluster using the following command:

   ```bash
   kind create cluster --config=kind/edw-deploy-cluster-config.yaml
   ```
   
2. Export the kubeconfig of the managed cluster:

   ```bash
   kind export kubeconfig --internal --name edw-deploy-cluster --kubeconfig ./kind/edw-deploy-cluster.kubeconfig
   ```
   
2. Create the management cluster using the following command:

   ```bash
   kind create cluster --config=kind/edw-managemnt-cluster-config.yaml
   ```
   
3. Install Project Sveltos in the management cluster:

   ```bash
   helm install projectsveltos projectsveltos/projectsveltos -n projectsveltos --create-namespace --set agent.managementCluster=true
   ```
   
4. Ensure all Sveltos components are running:

   ```bash
   kubectl get pods -n projectsveltos
   ```
   
5. Register the managed cluster with the management cluster:

   ```bash
   sveltosctl register cluster \        
    --namespace=default \
    --cluster=edw-deploy \
    --kubeconfig=./kind/edw-deploy-cluster.kubeconfig \
    --labels=environment=production,role=deploy,name=edw-deploy
   ```

6. Install NATS via Sveltos ClusterProfile:

    ```bash
    kubectl apply -f sveltos/cp-nats.yaml
    ```
   
7. Expose NATS service via a cloud-provider-kind LoadBalancer:

    ```bash
    sudo cloud-provider-kind -enable-lb-port-mapping
    ```
   
8. Get the LB proxy port on localhost:

    ```bash
    # Get the Envoy Proxy port mapped to NATS (4222)
    # e.g. `0.0.0.0:39889->4222/tcp` => mapped-port is 39889
    podman ps | grep 4222
    ```
   
9. Create a NATS context via the NATS CLI:
   ```bash
    nats context add edw-nats \
     --server nats://127.0.0.1:<mapped-port> \ 
     --user <nats-user> \ 
     --password <nats-password> \
     --select
    ```
   
10. Create the JetStream Stream:

    ```bash
    nats stream add customer-onboarding \
      --subjects customer-saved,user-saved,welcome-email-sent,marketing-notified,swag-ordered,touchpoints-created \
      --storage file --retention limits \
      --max-msgs="-1" --max-bytes="-1" --max-age=72h \
      --discard old --replicas=1 \
      --defaults
    ```
    