# ICT Agri Exercise 2025 - IoT Sensor Monitoring System

## 📋 Project Overview

This project is a complete IoT sensor monitoring system developed for the **ICT Agri Exercise 2025** class assignment. The system reads temperature and humidity data from a DHT22 sensor connected to a Raspberry Pi 4, processes the data through an automation workflow, stores it in a time-series database, and visualizes it in real-time dashboards.

**Key Features:**
- 🌡️ **Real-time Sensor Monitoring**: DHT22 temperature and humidity data collection
- 📊 **Data Visualization**: Grafana dashboards with time-series graphs and gauges
- 🤖 **AI-Powered Query Bot**: Telegram bot using Ollama AI for natural language data queries
- 🔄 **Automated Workflow**: Node-RED automation for data processing and bot responses
- 💾 **Time-Series Storage**: InfluxDB for efficient sensor data storage
- 📱 **Mobile Access**: Query sensor data anywhere via Telegram (@ictagri2025_bot)

The system integrates **Ollama AI (qwen2.5:7b-instruct)** to enable users to query historical sensor data using natural language through a Telegram bot, eliminating the need to learn database query languages.

## 🏗️ System Architecture

```
DHT22 Sensor (GPIO4) 
    ↓
Python Script (main.py)
    ↓
MQTT Broker (Mosquitto)
    ↓
Node-RED Workflow Automation
    ↓
InfluxDB Time-Series Database
    ↓
Grafana Dashboard Visualization

--- AI-Powered Query System ---

Telegram Bot (@ictagri2025_bot)
    ↓
Node-RED
    ↓
Ollama AI (Natural Language → Flux Query)
    ↓
InfluxDB Query
    ↓
Ollama AI (Process Results)
    ↓
Telegram Response
```

## 🔧 Hardware Requirements

- **Raspberry Pi 4** (or compatible model)
- **DHT22 (AM2302) Temperature & Humidity Sensor**
- Connection: GPIO4 pin
- Power supply for Raspberry Pi

## 💻 Software Stack

- **Python 3.13** - Sensor data collection
- **Docker & Docker Compose** - Container orchestration
- **Mosquitto MQTT** - Message broker
- **Node-RED** - Workflow automation
- **InfluxDB 2.7** - Time-series database
- **Grafana** - Data visualization

## 📦 Installation

### 1. Prerequisites

```bash
# Install Docker and Docker Compose (if not installed)
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Configure Docker DNS for internet connectivity
# This is required for containers to access external services (Telegram API, etc.)
sudo nano /etc/docker/daemon.json
```

**Add the following configuration** (replace with your WiFi gateway IP):

```json
{
  "dns": ["192.168.10.1"]
}
```

**Restart Docker and verify connectivity:**

```bash
# Restart Docker daemon
sudo systemctl restart docker

# Test DNS resolution
docker run --rm busybox nslookup google.com

# Test internet connectivity
docker run --rm busybox ping -c 2 google.com
```

> **Note**: The IP `192.168.10.1` is the WiFi gateway. If you have a different gateway, check with:
> ```bash
> ip route | grep default
> ```

```bash
# Install Python virtual environment
python3 -m venv ~/.venvs/agri_task
source ~/.venvs/agri_task/bin/activate
```

### 2. Install Python Dependencies

```bash
# Install all required packages from requirements.txt
pip install -r requirements.txt
```

### 3. Start Docker Services

```bash
# Navigate to project directory
cd /home/uwais/Applications/2025_agri_task_class

# Start all services
docker compose up -d

# Check status
docker compose ps
```

## 🚀 Usage

### Running the Sensor Script

**Manual Execution:**
```bash
# Activate virtual environment
source ~/.venvs/agri_task/bin/activate

# Run sensor monitoring
python main.py
```

The script will:
- Read DHT22 sensor every 2 seconds
- Publish data to MQTT topic `sensors/dht22`
- Display readings in console
- Automatically send to Node-RED flow via MQTT

### Auto-Start on Boot (systemd Service)

For production deployment, configure the sensor script to auto-start on Raspberry Pi boot.

**1. Create systemd service file:**

```bash
sudo nano /etc/systemd/system/agri-sensor.service
```

**2. Add service configuration:**

```ini
[Unit]
Description=ICT Agri Sensor Monitoring Service
After=network.target docker.service
Wants=docker.service

[Service]
Type=simple
User=uwais
Group=uwais
WorkingDirectory=/home/uwais/Applications/2025_agri_task_class
Environment="PATH=/home/uwais/.venvs/agri_task/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
ExecStart=/home/uwais/.venvs/agri_task/bin/python /home/uwais/Applications/2025_agri_task_class/main.py
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

**3. Enable and start service:**

```bash
# Reload systemd daemon
sudo systemctl daemon-reload

# Enable auto-start on boot
sudo systemctl enable agri-sensor.service

# Start service immediately
sudo systemctl start agri-sensor.service

# Check service status
sudo systemctl status agri-sensor.service
```

**4. Service management commands:**

```bash
# View real-time logs
sudo journalctl -u agri-sensor.service -f

# View last 50 log lines
sudo journalctl -u agri-sensor.service -n 50

# Restart service
sudo systemctl restart agri-sensor.service

# Stop service
sudo systemctl stop agri-sensor.service

# Disable auto-start
sudo systemctl disable agri-sensor.service
```

**Benefits:**
- ✅ Auto-start on Raspberry Pi boot
- ✅ Auto-restart if script crashes (every 10 seconds)
- ✅ Centralized logging via journalctl
- ✅ Runs as background daemon
- ✅ Easy management with systemctl commands

### Accessing Services

| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana** | http://192.168.10.6:3000 | admin / admin |
| **InfluxDB** | http://192.168.10.6:8086 | admin / adminpassword |
| **Node-RED** | http://192.168.10.6:1880 | - |
| **MQTT** | mqtt://192.168.10.6:1883 | No auth |

### Importing Configuration

**Node-RED Flow:**
```bash
# Import flow via UI:
# 1. Open Node-RED at http://192.168.10.6:1880
# 2. Menu (☰) → Import
# 3. Select file: resources/nodered-flow.json
# 4. Click Import
# 5. Deploy the flow
```

**Grafana Dashboard:**
```bash
# Import dashboard via UI:
# 1. Open Grafana at http://192.168.10.6:3000
# 2. Navigate to Dashboards → New → Import
# 3. Upload resources/grafana-dashboard.json
# 4. Select InfluxDB data source
# 5. Click Import
```

## 📊 Data Flow

### 1. Sensor Data Collection (Python)

The Python script reads DHT22 sensor and publishes JSON data:

```json
{
  "timestamp": "2025-12-03 12:30:45",
  "sensor": "DHT22",
  "location": "GPIO4",
  "temperature": 22.5,
  "humidity": 38.7,
  "unit_temp": "celsius",
  "unit_humidity": "percent"
}
```

### 2. Node-RED Flow

**Flow Structure:**
```
MQTT In → Function → InfluxDB Out
```

![Node-RED Flow](images/nodered.png)

**Function Node:**
- Parses MQTT JSON message
- Converts timestamp to nanoseconds
- Formats data for InfluxDB

**InfluxDB Out Node:**
- Writes data to InfluxDB
- Organization: `myorg`
- Bucket: `sensors`
- Measurement: `dht22`

### 3. InfluxDB Storage

**Data Structure:**
- **Measurement**: `dht22`
- **Tags**: `sensor=DHT22`, `location=GPIO4`
- **Fields**: `temperature`, `humidity`
- **Timestamp**: Unix nanoseconds

### 4. Grafana Visualization

![Grafana Dashboard](images/grafana.png)

**Dashboards include:**
- Time-series graph for temperature & humidity trends
- Gauge for current temperature reading
- Gauge for current humidity reading
- Real-time updates every 5 seconds

### 5. AI-Powered Telegram Bot 🤖

**Bot Username:** `@ictagri2025_bot`

**Overview:**
The system includes an intelligent Telegram bot that allows you to query sensor data using natural language. The bot uses **Ollama AI** to understand your request, generate appropriate Flux queries, retrieve data from InfluxDB, and present the results in a human-readable format.

**How It Works:**

```
User Message (Telegram)
    ↓
Node-RED Telegram Receiver
    ↓
Ollama AI (Convert to Flux Query)
    ↓
InfluxDB Query Execution
    ↓
Ollama AI (Format Results)
    ↓
Telegram Response to User
```

**Example Requests:**

```
• Average temperature last 3 hours
• Current humidity
• Maximum temperature today
• Min and average humidity today
• Temperature trend in the last 6 hours
• Show me humidity data from yesterday
• What's the highest temperature this week?
```

**Setup:**

1. **Start conversation with bot:**
   - Open Telegram
   - Search: `@ictagri2025_bot`
   - Click **Start** or send `/start`

2. **Send natural language queries:**
   - Type your question in plain English
   - Bot will automatically interpret and fetch data
   - Receive formatted response with sensor readings

**Technical Flow:**

![Node-RED Telegram Flow](images/nodered.png)

**Node-RED Flow Components:**
- **Telegram Receiver Node**: Listens for incoming messages
- **Ollama Prompt Node**: Converts natural language to Flux query
- **HTTP Request Node**: Executes query against InfluxDB
- **Ollama Analysis Node**: Formats query results into readable text
- **Telegram Sender Node**: Sends response back to user

**Ollama Configuration:**
- **Model**: `qwen2.5:7b-instruct`
- **Location**: Installed on external lab server (not on Raspberry Pi)
- **Reason**: Raspberry Pi has limited model support (tinyllama) which cannot generate accurate Flux queries. The qwen2.5:7b-instruct model provides better natural language understanding and query generation.
- **Task 1**: Natural Language → Flux Query generation
- **Task 2**: Query results → Human-readable summary
- **Connection**: Node-RED connects to Ollama server via HTTP API

**Telegram Bot Example:**

![Telegram Bot in Action](images/telegram.png)

**Benefits:**
- ✅ No need to learn Flux query language
- ✅ Access data anywhere via Telegram
- ✅ AI-powered contextual responses
- ✅ Natural conversation interface
- ✅ Real-time data access from mobile device

## 🔍 Querying Data

![InfluxDB Data](images/influx.png)

### Using InfluxDB CLI

```bash
# Query last 1 hour of data
docker exec -it influxdb influx query '
from(bucket: "sensors")
  |> range(start: -1h)
  |> filter(fn: (r) => r._measurement == "dht22")
  |> filter(fn: (r) => r._field == "temperature" or r._field == "humidity")
' --org myorg --token mytoken123456789
```

### Using Grafana Query

```flux
from(bucket: "sensors")
  |> range(start: v.timeRangeStart, stop: v.timeRangeStop)
  |> filter(fn: (r) => r._measurement == "dht22")
  |> filter(fn: (r) => r._field == "temperature" or r._field == "humidity")
  |> aggregateWindow(every: v.windowPeriod, fn: mean, createEmpty: false)
```

## ⚙️ Configuration

### InfluxDB Configuration

- **Organization**: `myorg`
- **Bucket**: `sensors`
- **Token**: `mytoken123456789`
- **Retention**: Unlimited

### MQTT Configuration

- **Broker**: `mosquitto:1883`
- **Topic**: `sensors/dht22`
- **QoS**: 0
- **Authentication**: None

### Timezone Settings

All services configured with timezone: **Asia/Tokyo (JST)**

## 🛠️ Troubleshooting

### Sensor Not Reading

```bash
# Check GPIO permissions
sudo usermod -aG gpio $USER

# Verify sensor connection
python -c "import board; import adafruit_dht; dht = adafruit_dht.DHT22(board.D4)"
```

### Data Not Appearing in InfluxDB

```bash
# Check Node-RED flow status
# Ensure flow is Deployed

# Check Node-RED logs
docker compose logs -f nodered

# Verify MQTT messages
docker exec -it mosquitto mosquitto_sub -h localhost -t "sensors/dht22" -v

# Check Node-RED debug panel
# Open http://192.168.10.6:1880 and check Debug tab
```

### Grafana Dashboard Not Showing Data

```bash
# Test InfluxDB connection
docker exec -it influxdb influx query '
from(bucket: "sensors")
  |> range(start: 0)
  |> filter(fn: (r) => r._measurement == "dht22")
  |> limit(n: 5)
' --org myorg --token mytoken123456789

# Adjust time range in Grafana dashboard
# Use absolute time range or increase window period
```

## 📁 Project Structure

```
2025_agri_task_class/
├── main.py                          # Main sensor reading script
├── requirements.txt                 # Python dependencies
├── docker-compose.yml               # Docker services configuration
├── Dockerfile                       # Custom Node-RED image
├── README.md                        # This documentation
├── resources/
│   ├── nodered-flow.json           # Node-RED flow export
│   └── grafana-dashboard.json      # Grafana dashboard export
├── mosquitto/
│   └── config/
│       └── mosquitto.conf          # MQTT broker config
└── .venv/                          # Python virtual environment
```

## 🔄 Maintenance

### Restart Services

```bash
# Restart all services
docker compose restart

# Restart specific service
docker compose restart grafana
docker compose restart influxdb
docker compose restart nodered
```

### Backup Data

```bash
# Backup InfluxDB data
docker exec influxdb tar czf /tmp/influxdb-backup.tar.gz /var/lib/influxdb2
docker cp influxdb:/tmp/influxdb-backup.tar.gz ./backups/

# Backup Grafana dashboards
docker exec grafana tar czf /tmp/grafana-backup.tar.gz /var/lib/grafana
docker cp grafana:/tmp/grafana-backup.tar.gz ./backups/
```

### Clean Up

```bash
# Stop all services
docker compose down

# Remove all data (WARNING: destructive!)
docker compose down -v

# Remove old sensor data
docker exec -it influxdb influx delete \
  --bucket sensors \
  --start 1970-01-01T00:00:00Z \
  --stop 2025-11-01T00:00:00Z \
  --predicate '_measurement="dht22"'
```

## 📈 Performance Metrics

- **Sensor Reading Interval**: 2 seconds
- **Data Retention**: Unlimited
- **Dashboard Refresh Rate**: 5 seconds
- **Average Latency**: < 1 second (sensor to dashboard)

## 🎯 Project Goals

This project demonstrates:
- ✅ IoT sensor integration with Raspberry Pi
- ✅ Real-time data collection and processing
- ✅ Message broker implementation (MQTT)
- ✅ Workflow automation with Node-RED
- ✅ Time-series database usage
- ✅ Data visualization and monitoring
- ✅ Containerized microservices architecture

## 👨‍💻 Author

**ICT Agri Exercise 2025**
- Student: Uwais
- Institution: Agricultural ICT Class
- Date: December 2025

## 📝 License

This project is created for educational purposes as part of the ICT Agri Exercise 2025 class assignment.

## 🙏 Acknowledgments

- Raspberry Pi Foundation for hardware platform
- Adafruit for DHT22 sensor libraries
- InfluxData for time-series database
- Grafana Labs for visualization platform
- Node-RED for workflow automation

---

**Last Updated**: December 3, 2025
**Version**: 1.0.0
