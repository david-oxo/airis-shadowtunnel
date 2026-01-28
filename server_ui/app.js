const express = require('express');
const bodyParser = require('body-parser');
const { exec } = require('child_process');
const fs = require('fs');
const app = express();
const PORT = process.env.AIRIS_PANEL_PORT || 8080;

app.use(express.static('public'));
app.use(bodyParser.json());

app.get('/api/scan', (req, res) => {
    exec('nmcli -t -f SSID,SIGNAL dev wifi list --rescan yes', (error, stdout, stderr) => {
        if (error) return res.status(500).json({ error: "Error escaneando" });
        const networks = stdout.split('\n').filter(l => l.length > 0).map(l => {
            const [ssid, signal] = l.split(':');
            return { ssid, signal: parseInt(signal) };
        }).filter(n => n.ssid !== '');
        const unique = [...new Map(networks.map(item => [item['ssid'], item])).values()];
        res.json(unique);
    });
});

app.post('/api/connect', (req, res) => {
    const { ssid, password } = req.body;
    const cmd = `nmcli dev wifi connect "${ssid}" password "${password}"`;
    exec(cmd, (error) => {
        if (error) return res.status(400).json({ success: false, message: "Error al conectar" });
        res.json({ success: true, message: "Conectado. Iniciando VPN." });
    });
});

app.post('/api/disconnect', (req, res) => {
    exec('nmcli dev disconnect wlan0', () => {
        if(fs.existsSync('/dev/shm/iris_state')) fs.unlinkSync('/dev/shm/iris_state');
        res.json({ success: true });
    });
});

app.get('/api/status', (req, res) => {
    exec('ip addr show tun0', (err) => {
        res.json({
            project: "Airis ShadowTunnel",
            version: process.env.VERSION || "1.0",
            status: !err ? "SECURE" : "AWAITING_CONNECTION",
            uptime: process.uptime()
        });
    });
});

app.listen(PORT, () => { console.log(`Running on ${PORT}`); });
