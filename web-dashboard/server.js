/**
 * DONATION IDR PACK - Middleware Server
 * Node.js Express server that:
 * 1. Receives webhooks from Saweria/Socialbuzz/Bagi-Bagi
 * 2. Queues donations for Roblox to poll
 * 3. Serves the web dashboard
 * 4. Provides API for test donations
 * 
 * Deploy this on Vercel, Railway, Render, or any Node.js host
 */

const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
app.use(express.json());
app.use(cors());
app.use(express.static(path.join(__dirname)));

// ============================================================
// IN-MEMORY STORAGE (use Redis/DB for production)
// ============================================================
const donationQueue = [];    // Pending donations for Roblox to poll
const donationHistory = [];  // All processed donations
const serverStatuses = {};   // Server status updates
const CONFIG = {
    SERVER_SECRET: process.env.SERVER_SECRET || 'CHANGE_THIS_TO_A_RANDOM_STRING',
    PORT: process.env.PORT || 3000,
};


// ============================================================
// AUTH MIDDLEWARE
// ============================================================
function authMiddleware(req, res, next) {
    const token = req.headers.authorization?.replace('Bearer ', '') || req.query.secret;
    if (token !== CONFIG.SERVER_SECRET) {
        return res.status(401).json({ error: 'Unauthorized' });
    }
    next();
}

// ============================================================
// WEBHOOK ENDPOINTS (receive from donation platforms)
// ============================================================

// Saweria Webhook
app.post('/webhook/saweria', (req, res) => {
    const data = req.body;
    console.log('[Saweria] Webhook received:', JSON.stringify(data));

    const donation = {
        donator_name: data.donator_name || data.name || 'Anonymous',
        amount: data.amount || 0,
        message: data.message || '',
        platform: 'Saweria',
        target_player: data.target_player || null,
        created_at: Date.now(),
        id: generateId(),
    };

    donationQueue.push(donation);
    donationHistory.push(donation);
    trimHistory();

    res.json({ success: true, message: 'Donation queued' });
});

// Socialbuzz Webhook
app.post('/webhook/socialbuzz', (req, res) => {
    const data = req.body;
    console.log('[Socialbuzz] Webhook received:', JSON.stringify(data));

    const donation = {
        supporter_name: data.supporter_name || data.name || 'Anonymous',
        amount_raw: data.amount_raw || data.amount || 0,
        message: data.message || data.note || '',
        platform: 'Socialbuzz',
        target_player: data.target_player || null,
        timestamp: Date.now(),
        id: generateId(),
    };

    donationQueue.push(donation);
    donationHistory.push(donation);
    trimHistory();

    res.json({ success: true, message: 'Donation queued' });
});

// Bagi-Bagi Webhook
app.post('/webhook/bagibagi', (req, res) => {
    const data = req.body;
    console.log('[BagiBagi] Webhook received:', JSON.stringify(data));

    const donation = {
        sender_name: data.sender_name || data.from || 'Anonymous',
        amount: data.amount || 0,
        message: data.message || data.text || '',
        platform: 'BagiBagi',
        target_player: data.target_player || null,
        time: Date.now(),
        id: generateId(),
    };

    donationQueue.push(donation);
    donationHistory.push(donation);
    trimHistory();

    res.json({ success: true, message: 'Donation queued' });
});


// ============================================================
// ROBLOX POLLING ENDPOINT (called from Roblox HttpService)
// ============================================================
app.get('/api/poll', authMiddleware, (req, res) => {
    const platform = req.query.platform;
    const serverId = req.query.server_id;

    // Return pending donations and clear them
    let pending;
    if (platform) {
        pending = donationQueue.filter(d => 
            d.platform && d.platform.toLowerCase() === platform.toLowerCase()
        );
        // Remove returned items from queue
        for (const item of pending) {
            const idx = donationQueue.indexOf(item);
            if (idx > -1) donationQueue.splice(idx, 1);
        }
    } else {
        pending = [...donationQueue];
        donationQueue.length = 0;
    }

    res.json({
        success: true,
        donations: pending,
        count: pending.length,
        server_id: serverId,
    });
});

// ============================================================
// SERVER STATUS ENDPOINT
// ============================================================
app.post('/api/status/update', authMiddleware, (req, res) => {
    const data = req.body;
    if (data.server_id) {
        serverStatuses[data.server_id] = {
            ...data,
            last_update: Date.now(),
        };
    }
    res.json({ success: true });
});

app.get('/api/status', authMiddleware, (req, res) => {
    const serverId = req.query.server_id;
    if (serverId && serverStatuses[serverId]) {
        res.json({ success: true, data: serverStatuses[serverId] });
    } else {
        res.json({ success: true, data: serverStatuses });
    }
});

// ============================================================
// DASHBOARD API ENDPOINTS
// ============================================================
app.get('/api/history', authMiddleware, (req, res) => {
    const limit = parseInt(req.query.limit) || 50;
    res.json({
        success: true,
        donations: donationHistory.slice(-limit).reverse(),
    });
});

app.post('/api/test-donation', authMiddleware, (req, res) => {
    const { donorName, amount, message, platform } = req.body;

    const donation = {
        donator_name: donorName || 'TestUser',
        amount: amount || 50000,
        message: message || 'Test donation',
        platform: platform || 'Saweria',
        target_player: req.body.targetPlayer || null,
        created_at: Date.now(),
        id: generateId(),
        is_test: true,
    };

    donationQueue.push(donation);
    donationHistory.push(donation);

    console.log('[Test] Donation queued:', JSON.stringify(donation));
    res.json({ success: true, donation });
});


// ============================================================
// UTILITY FUNCTIONS
// ============================================================
function generateId() {
    return Date.now().toString(36) + Math.random().toString(36).substr(2, 9);
}

function trimHistory() {
    if (donationHistory.length > 500) {
        donationHistory.splice(0, donationHistory.length - 500);
    }
}

// ============================================================
// HEALTH CHECK
// ============================================================
app.get('/api/health', (req, res) => {
    res.json({
        status: 'ok',
        uptime: process.uptime(),
        queue_size: donationQueue.length,
        total_processed: donationHistory.length,
        servers_online: Object.keys(serverStatuses).length,
    });
});

// ============================================================
// START SERVER
// ============================================================
app.listen(CONFIG.PORT, () => {
    console.log(`[DonationPack] Middleware server running on port ${CONFIG.PORT}`);
    console.log(`[DonationPack] Dashboard: http://localhost:${CONFIG.PORT}`);
    console.log(`[DonationPack] Webhook URLs:`);
    console.log(`  - Saweria:    http://localhost:${CONFIG.PORT}/webhook/saweria`);
    console.log(`  - Socialbuzz: http://localhost:${CONFIG.PORT}/webhook/socialbuzz`);
    console.log(`  - BagiBagi:   http://localhost:${CONFIG.PORT}/webhook/bagibagi`);
});
