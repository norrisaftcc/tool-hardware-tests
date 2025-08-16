#!/bin/bash

echo "GPU Power Monitoring for RTX 5060 Ti"
echo "====================================="
echo "Recording power usage every second. Press Ctrl+C to stop."
echo ""
echo "Time, Power Draw (W), Power Limit (W), Temperature (C), GPU Utilization (%)"

while true; do
    timestamp=$(date +"%H:%M:%S")
    gpu_data=$(nvidia-smi --query-gpu=power.draw,power.limit,temperature.gpu,utilization.gpu --format=csv,noheader,nounits)
    echo "$timestamp, $gpu_data"
    sleep 1
done