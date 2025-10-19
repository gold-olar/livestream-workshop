#!/bin/bash

echo "🚀 Setting up MediaMTX Monitoring..."

# Create prometheus config
cat > prometheus.yml << 'PROM'
global:
  scrape_interval: 5s
  evaluation_interval: 5s

scrape_configs:
  - job_name: 'mediamtx'
    static_configs:
      - targets: ['host.docker.internal:9998']
    metrics_path: /metrics
PROM

# Stop and remove existing containers if any
docker rm -f prometheus grafana 2>/dev/null || true

# Start Prometheus
docker run -d \
  --name prometheus \
  -p 9090:9090 \
  -v $(pwd)/prometheus.yml:/etc/prometheus/prometheus.yml \
  prom/prometheus

# Start Grafana
docker run -d \
  --name grafana \
  -p 3001:3000 \
  -e GF_SECURITY_ADMIN_PASSWORD=admin \
  -e GF_AUTH_ANONYMOUS_ENABLED=true \
  grafana/grafana

echo "⏳ Waiting for services to start..."
sleep 10

echo "✅ Setup complete!"
echo "📊 Prometheus: http://localhost:9090"
echo "📈 Grafana: http://localhost:3001 (admin/admin)"
echo ""
echo "Next steps:"
echo "1. Go to http://localhost:3001"
echo "2. Add Prometheus data source (http://prometheus:9090)"
echo "3. Import the dashboard JSON"
