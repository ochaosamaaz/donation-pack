/**
 * DONATION IDR PACK - Web Dashboard
 * Test Page Donations With Login Page
 * Monitor server status, send test donations, view leaderboards
 */

// State
let authToken = null;
let serverInfo = null;
let pollInterval = null;

// ============================================================
// LOGIN
// ============================================================
function doLogin() {
    const secretKey = document.getElementById('secretKey').value.trim();
    const serverId = document.getElementById('serverId').value.trim();
    const errorMsg = document.getElementById('errorMsg');

    if (!secretKey || !serverId) {
        errorMsg.textContent = 'Please fill in all fields';
        errorMsg.style.display = 'block';
        return;
    }

    // Store credentials
    authToken = secretKey;
    serverInfo = { serverId: serverId };

    // Save to session
    sessionStorage.setItem('authToken', authToken);
    sessionStorage.setItem('serverInfo', JSON.stringify(serverInfo));

    // Show dashboard
    showDashboard();
}


function showDashboard() {
    document.getElementById('loginPage').style.display = 'none';
    document.getElementById('dashboardPage').style.display = 'block';

    document.getElementById('dashboardPage').innerHTML = `
        <div class="dashboard">
            <header class="dash-header">
                <h1>DONATION PACK DASHBOARD</h1>
                <div class="header-info">
                    <span class="status-badge" id="statusBadge">CONNECTING...</span>
                    <button class="btn-logout" onclick="doLogout()">Logout</button>
                </div>
            </header>

            <div class="dash-grid">
                <!-- Server Status Card -->
                <div class="card">
                    <h3>Server Status</h3>
                    <div class="status-grid">
                        <div class="stat-item">
                            <span class="stat-label">Server ID</span>
                            <span class="stat-value" id="statServerId">-</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-label">Players</span>
                            <span class="stat-value" id="statPlayers">-</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-label">Uptime</span>
                            <span class="stat-value" id="statUptime">-</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-label">Effects</span>
                            <span class="stat-value" id="statEffects">-</span>
                        </div>
                    </div>
                </div>

                <!-- Test Donation Card -->
                <div class="card">
                    <h3>Test Donation</h3>
                    <div class="form-group">
                        <label>Donor Name</label>
                        <input type="text" id="testDonorName" placeholder="TestUser" value="TestUser">
                    </div>
                    <div class="form-group">
                        <label>Amount (IDR)</label>
                        <input type="number" id="testAmount" placeholder="50000" value="50000">
                    </div>
                    <div class="form-group">
                        <label>Message</label>
                        <input type="text" id="testMessage" placeholder="Test donation!" value="Semangat!">
                    </div>
                    <div class="form-group">
                        <label>Platform</label>
                        <select id="testPlatform">
                            <option value="Saweria">Saweria</option>
                            <option value="Socialbuzz">Socialbuzz</option>
                            <option value="BagiBagi">Bagi-Bagi</option>
                        </select>
                    </div>
                    <button class="btn-action" onclick="sendTestDonation()">Send Test Donation</button>
                </div>

                <!-- Leaderboard Card -->
                <div class="card card-wide">
                    <h3>Leaderboard</h3>
                    <div class="leaderboard-tabs">
                        <button class="tab-btn active" onclick="switchTab('alltime')">All Time</button>
                        <button class="tab-btn" onclick="switchTab('daily')">Daily</button>
                    </div>
                    <div class="leaderboard-list" id="leaderboardList">
                        <div class="empty-state">No donation data yet</div>
                    </div>
                </div>

                <!-- Recent Donations -->
                <div class="card card-wide">
                    <h3>Recent Donations</h3>
                    <div class="donation-list" id="donationList">
                        <div class="empty-state">Waiting for donations...</div>
                    </div>
                </div>

                <!-- Donation Log -->
                <div class="card card-full">
                    <h3>Activity Log</h3>
                    <div class="log-container" id="logContainer">
                        <div class="log-entry">[System] Dashboard connected</div>
                    </div>
                </div>
            </div>
        </div>
    `;

    addDashboardStyles();
    startPolling();
    addLog('[System] Logged in successfully');
    addLog('[System] Server ID: ' + serverInfo.serverId);
}


// ============================================================
// DASHBOARD FUNCTIONS
// ============================================================
function doLogout() {
    sessionStorage.clear();
    authToken = null;
    serverInfo = null;
    if (pollInterval) clearInterval(pollInterval);
    location.reload();
}

function startPolling() {
    fetchServerStatus();
    pollInterval = setInterval(fetchServerStatus, 10000);
}

async function fetchServerStatus() {
    try {
        // In production, this would hit your middleware API
        // For now, simulate with local state
        const badge = document.getElementById('statusBadge');
        badge.textContent = 'ONLINE';
        badge.classList.add('online');

        document.getElementById('statServerId').textContent = 
            serverInfo.serverId.substring(0, 8) + '...';
        document.getElementById('statPlayers').textContent = '-';
        document.getElementById('statUptime').textContent = '-';
        document.getElementById('statEffects').textContent = 'ON';

        addLog('[Poll] Server status updated');
    } catch (err) {
        const badge = document.getElementById('statusBadge');
        badge.textContent = 'OFFLINE';
        badge.classList.remove('online');
        addLog('[Error] Failed to fetch status: ' + err.message);
    }
}

async function sendTestDonation() {
    const donorName = document.getElementById('testDonorName').value;
    const amount = document.getElementById('testAmount').value;
    const message = document.getElementById('testMessage').value;
    const platform = document.getElementById('testPlatform').value;

    try {
        // In production: POST to middleware which queues the donation
        addLog(`[Test] Sending: ${donorName} - Rp${amount} (${platform})`);

        // Simulate adding to recent donations list
        addDonationEntry({
            donorName, amount, message, platform,
            timestamp: new Date().toLocaleTimeString()
        });

        addLog(`[Test] Donation sent successfully!`);
    } catch (err) {
        addLog(`[Error] ${err.message}`);
    }
}

function switchTab(tab) {
    const buttons = document.querySelectorAll('.tab-btn');
    buttons.forEach(b => b.classList.remove('active'));
    event.target.classList.add('active');
    addLog(`[UI] Switched to ${tab} leaderboard`);
}

function addDonationEntry(data) {
    const list = document.getElementById('donationList');
    const empty = list.querySelector('.empty-state');
    if (empty) empty.remove();

    const entry = document.createElement('div');
    entry.className = 'donation-entry';
    entry.innerHTML = `
        <div class="dono-info">
            <span class="dono-name">${data.donorName}</span>
            <span class="dono-platform ${data.platform.toLowerCase()}">${data.platform}</span>
        </div>
        <div class="dono-details">
            <span class="dono-amount">Rp${Number(data.amount).toLocaleString('id-ID')}</span>
            <span class="dono-msg">${data.message}</span>
        </div>
        <span class="dono-time">${data.timestamp}</span>
    `;
    list.prepend(entry);
}

function addLog(message) {
    const container = document.getElementById('logContainer');
    if (!container) return;
    const entry = document.createElement('div');
    entry.className = 'log-entry';
    const time = new Date().toLocaleTimeString();
    entry.textContent = `[${time}] ${message}`;
    container.appendChild(entry);
    container.scrollTop = container.scrollHeight;
}


// ============================================================
// DASHBOARD STYLES (injected after login)
// ============================================================
function addDashboardStyles() {
    const style = document.createElement('style');
    style.textContent = `
        .dashboard { padding: 20px; max-width: 1400px; margin: 0 auto; }
        
        .dash-header {
            display: flex; justify-content: space-between; align-items: center;
            padding: 20px 0; border-bottom: 1px solid rgba(255,255,255,0.1);
            margin-bottom: 20px;
        }
        .dash-header h1 {
            font-size: 20px;
            background: linear-gradient(90deg, #00d2ff, #7b2ff7);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
        }
        .header-info { display: flex; gap: 12px; align-items: center; }
        
        .status-badge {
            padding: 6px 14px; border-radius: 20px; font-size: 11px;
            font-weight: bold; background: #333; color: #888;
        }
        .status-badge.online { background: #0a3d0a; color: #4cff4c; }
        
        .btn-logout {
            padding: 8px 16px; background: rgba(255,50,50,0.2);
            border: 1px solid rgba(255,50,50,0.3); border-radius: 6px;
            color: #ff6666; cursor: pointer; font-size: 12px;
        }
        .btn-logout:hover { background: rgba(255,50,50,0.3); }
        
        .dash-grid {
            display: grid; grid-template-columns: 1fr 1fr;
            gap: 20px;
        }
        
        .card {
            background: rgba(255,255,255,0.03);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 12px; padding: 24px;
        }
        .card h3 { font-size: 14px; color: #aaa; margin-bottom: 16px; text-transform: uppercase; }
        .card-wide { grid-column: span 1; }
        .card-full { grid-column: span 2; }
        
        .status-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .stat-item { text-align: center; padding: 12px; background: rgba(0,0,0,0.2); border-radius: 8px; }
        .stat-label { display: block; font-size: 11px; color: #666; margin-bottom: 4px; }
        .stat-value { display: block; font-size: 18px; font-weight: bold; color: #fff; }
        
        .form-group { margin-bottom: 12px; }
        .form-group label { display: block; font-size: 11px; color: #888; margin-bottom: 4px; }
        .form-group input, .form-group select {
            width: 100%; padding: 10px; background: rgba(0,0,0,0.3);
            border: 1px solid rgba(255,255,255,0.1); border-radius: 6px;
            color: #fff; font-size: 13px;
        }
        .form-group select { appearance: none; }
        
        .btn-action {
            width: 100%; padding: 12px; background: linear-gradient(90deg, #7b2ff7, #00d2ff);
            border: none; border-radius: 6px; color: #fff; font-weight: bold;
            cursor: pointer; margin-top: 8px;
        }
        .btn-action:hover { opacity: 0.9; }
        
        .leaderboard-tabs { display: flex; gap: 8px; margin-bottom: 12px; }
        .tab-btn {
            padding: 6px 16px; background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.1); border-radius: 20px;
            color: #888; cursor: pointer; font-size: 12px;
        }
        .tab-btn.active { background: #7b2ff7; color: #fff; border-color: #7b2ff7; }
        
        .leaderboard-list, .donation-list {
            max-height: 200px; overflow-y: auto;
        }
        .empty-state { color: #555; font-size: 13px; text-align: center; padding: 20px; }
        
        .donation-entry {
            padding: 10px; border-bottom: 1px solid rgba(255,255,255,0.05);
        }
        .dono-info { display: flex; justify-content: space-between; margin-bottom: 4px; }
        .dono-name { font-weight: bold; font-size: 13px; }
        .dono-platform { font-size: 10px; padding: 2px 8px; border-radius: 10px; }
        .dono-platform.saweria { background: rgba(255,165,0,0.2); color: #ffa500; }
        .dono-platform.socialbuzz { background: rgba(0,200,255,0.2); color: #00c8ff; }
        .dono-platform.bagibagi { background: rgba(0,255,100,0.2); color: #00ff64; }
        .dono-details { display: flex; justify-content: space-between; }
        .dono-amount { color: #4cff4c; font-weight: bold; font-size: 14px; }
        .dono-msg { color: #888; font-size: 12px; }
        .dono-time { color: #555; font-size: 10px; }
        
        .log-container {
            max-height: 150px; overflow-y: auto; background: rgba(0,0,0,0.3);
            border-radius: 6px; padding: 10px; font-family: monospace; font-size: 11px;
        }
        .log-entry { padding: 2px 0; color: #888; }
        
        @media (max-width: 768px) {
            .dash-grid { grid-template-columns: 1fr; }
            .card-full { grid-column: span 1; }
        }
    `;
    document.head.appendChild(style);
}

// ============================================================
// AUTO-LOGIN FROM SESSION
// ============================================================
window.addEventListener('load', function() {
    const savedToken = sessionStorage.getItem('authToken');
    const savedServer = sessionStorage.getItem('serverInfo');
    if (savedToken && savedServer) {
        authToken = savedToken;
        serverInfo = JSON.parse(savedServer);
        showDashboard();
    }
});
