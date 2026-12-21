/* Syncgram — Syncthekey edition · interactive preview
   Mirrors the SwiftUI showcase in ../SyncgramApp/Sources and the Qt design
   tokens from ZilchKeyHunter/qt (Theme.qml, Btn.qml, Switch.qml, Toast.qml,
   Field.qml, AccountCard.qml, Dashboard.qml). */
(() => {
  'use strict';

  // ───────────────────────── icons ─────────────────────────

  const stroke = (paths, extra = '') =>
    `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" ${extra}>${paths}</svg>`;

  const ICONS = {
    paperplane: `<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M21.7 2.3a1 1 0 0 0-1.05-.24L2.6 8.9a1 1 0 0 0 .04 1.88l7.2 2.36 2.36 7.2a1 1 0 0 0 1.88.04l6.84-18.05a1 1 0 0 0-.22-1.03z"/></svg>`,
    chats: stroke('<path d="M4 6.5A2.5 2.5 0 0 1 6.5 4h11A2.5 2.5 0 0 1 20 6.5v7A2.5 2.5 0 0 1 17.5 16H10l-4 3.5V16H6.5A2.5 2.5 0 0 1 4 13.5z"/>'),
    sync: stroke('<path d="M13 2 4.5 13.5H11L10 22l8.5-11.5H12z"/>'),
    settings: stroke('<circle cx="12" cy="12" r="3.2"/><path d="M12 2.6v2.8M12 18.6v2.8M2.6 12h2.8M18.6 12h2.8M5.4 5.4l2 2M16.6 16.6l2 2M18.6 5.4l-2 2M7.4 16.6l-2 2"/>'),
    compose: stroke('<path d="M12 20h8"/><path d="M16.5 3.5a2.12 2.12 0 0 1 3 3L8 18l-4 1 1-4z"/>'),
    search: stroke('<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/>'),
    back: stroke('<path d="M14.5 5 8 12l6.5 7"/>', 'stroke-width="2.2"'),
    info: stroke('<circle cx="12" cy="12" r="9"/><path d="M12 11v5"/><path d="M12 7.5v.4"/>'),
    send: stroke('<path d="M12 19V5"/><path d="m5.5 11.5 6.5-6.5 6.5 6.5"/>', 'stroke-width="2.2"'),
    check: stroke('<path d="m4.5 12.5 5 5L20 6.5"/>', 'stroke-width="2.4"'),
    checkSmall: stroke('<path d="m4 12.5 5.2 5.2L20 6.5"/>', 'stroke-width="3"'),
    bolt: stroke('<path d="M13 2 4.5 13.5H11L10 22l8.5-11.5H12z"/>'),
    warn: stroke('<circle cx="12" cy="12" r="9"/><path d="M12 7v6.5"/><path d="M12 16.8v.4"/>'),
    pin: stroke('<path d="M9 3.5h6l-.9 5.4 2.9 3v1.6H7v-1.6l2.9-3z"/><path d="M12 13.5V21"/>', 'stroke-width="1.7"'),
    mute: stroke('<path d="M4 4l16 16"/><path d="M8.7 5.2A5.5 5.5 0 0 1 17.5 10c0 3 1 4.5 1.4 5.2"/><path d="M6 15.2c.7-1 1.2-2.5 1.2-5.2"/><path d="M6 15.5h11.5"/><path d="M10 19.2a2.1 2.1 0 0 0 3.9 0"/>', 'stroke-width="1.7"'),
    group: stroke('<circle cx="9" cy="8" r="3"/><path d="M3 20a6 6 0 0 1 12 0"/><path d="M16 5.3a3 3 0 0 1 0 5.4"/><path d="M17.5 14.3A6 6 0 0 1 21 20"/>', 'stroke-width="1.7"'),
    swap: stroke('<path d="M7 4v15"/><path d="m3.5 7.5 3.5-3.5 3.5 3.5"/><path d="M17 20V5"/><path d="m13.5 16.5 3.5 3.5 3.5-3.5"/>'),
    devices: stroke('<rect x="2.5" y="4.5" width="12.5" height="9.5" rx="1.8"/><path d="M6 18.5h5"/><path d="M8.75 14v4.5"/><rect x="16.2" y="8.5" width="5.3" height="10" rx="1.5" fill="var(--surface)"/>', 'stroke-width="1.7"'),
    phone: stroke('<rect x="7" y="2.5" width="10" height="19" rx="2.4"/><path d="M11 18.4h2"/>', 'stroke-width="1.7"'),
    laptop: stroke('<rect x="4" y="4.5" width="16" height="10.5" rx="1.8"/><path d="M2 19h20"/>', 'stroke-width="1.7"'),
    wifi: stroke('<path d="M2.5 9a14 14 0 0 1 19 0"/><path d="M5.5 12.5a9.5 9.5 0 0 1 13 0"/><path d="M8.5 16a5 5 0 0 1 7 0"/><path d="M12 19.2v.3"/>'),
    clock: stroke('<circle cx="12" cy="12" r="9"/><path d="M12 7v5.2l3.4 2"/>'),
    gauge: stroke('<path d="M4 17a9 9 0 1 1 16 0"/><path d="m12 13 4-4"/><path d="M12 17h.01"/>'),
    power: stroke('<path d="M12 3v9"/><path d="M6.3 6.8a8 8 0 1 0 11.4 0"/>'),
    bell: stroke('<path d="M6 15.5V10a6 6 0 0 1 12 0v5.5l1.5 1.5h-15z"/><path d="M10 19.5a2.1 2.1 0 0 0 4 0"/>', 'stroke-width="1.7"'),
    circle: stroke('<circle cx="12" cy="12" r="9"/><path d="M12 11v5"/><path d="M12 7.5v.4"/>'),
  };

  // ───────────────────────── data ─────────────────────────

  const ACCENTS = [
    { name: 'Periwinkle', accent: '#4E6CEC', hover: '#6480F8', soft: '#1E284A', bubble: '#3D56C4' },
    { name: 'Mint', accent: '#55C98A', hover: '#79DCAB', soft: '#18382A', bubble: '#2C8A5E' },
    { name: 'Coral', accent: '#E4585B', hover: '#F0787B', soft: '#3A1D22', bubble: '#A63D40' },
    { name: 'Amber', accent: '#E7B55A', hover: '#F2C878', soft: '#3A2E18', bubble: '#9C7430' },
  ];

  const FOLDERS = ['All', 'Unread', 'Groups', 'Personal'];

  const TABS = [
    { id: 'chats', title: 'Chats', icon: ICONS.chats },
    { id: 'sync', title: 'Sync', icon: ICONS.sync },
    { id: 'settings', title: 'Settings', icon: ICONS.settings },
  ];

  const PALETTE = [
    ['bg', '#090B10'], ['surface', '#12151C'], ['surfaceHover', '#171B23'], ['input', '#0C0F14'],
    ['border', '#1F252F'], ['hairline', '#191E27'], ['accent', '#4E6CEC'], ['accentHover', '#6480F8'],
    ['accentSoft', '#1E284A'], ['text', '#F2F4F8'], ['textSoft', '#D8DEE9'], ['muted', '#878F9E'],
    ['dim', '#5C6472'], ['warn', '#E4585B'], ['ok', '#55C98A'],
  ];

  const REPLIES = [
    'Synced. Anything else?',
    'Got it — delivered through the Syncgram bridge.',
    'Nice. The theme looks sharp on that one.',
    'Locked in. Latency is holding under 50 ms.',
  ];

  function seedChats() {
    return [
      {
        id: 1, name: 'Syncgram', handle: '@syncgram', isGroup: false, online: true, tint: '#4E6CEC',
        time: 'now', unread: 2, pinned: true, muted: false,
        messages: [
          { text: 'Welcome to Syncgram 2.6.9.', out: false, time: '09:41' },
          { text: 'This is the Telegram client rebuilt in the Syncthekey look: night surfaces, periwinkle accent, 5 pt corners.', out: false, time: '09:41' },
          { text: 'Buttons squeeze to 0.96 on press, switches slide in 220 ms, toasts come in from the right and leave after 3 s.', out: false, time: '09:42' },
          { text: 'And the real iOS fork in Nicegram-iOS-master got the same palette, icon and bundle id.', out: true, time: '09:44' },
          { text: 'Try the Sync tab — live ping, sessions, uptime.', out: false, time: '09:45' },
        ],
      },
      {
        id: 2, name: 'Alina Morozova', handle: '@alinam', isGroup: false, online: true, tint: '#E4585B',
        time: '12:18', unread: 1, pinned: false, muted: false,
        messages: [
          { text: 'Did the new theme land in the nightly?', out: false, time: '12:14' },
          { text: 'Yes — Syncgram Night is the default now, accent 4E6CEC.', out: true, time: '12:15' },
          { text: 'The outgoing bubbles look so much better in periwinkle than in gold.', out: false, time: '12:16' },
          { text: 'Sent the build to TestFlight, check it', out: false, time: '12:18' },
        ],
      },
      {
        id: 3, name: 'Design Crew', handle: '@designcrew', isGroup: true, online: false, tint: '#55C98A',
        time: '11:52', unread: 4, pinned: true, muted: false,
        messages: [
          { text: 'New app icon is up — periwinkle square, white plane, two sync arrows.', out: false, time: '11:40' },
          { text: 'Checked it at 180, 120 and 60. Still reads.', out: true, time: '11:44' },
          { text: 'Max: icon reads well at 60 pt', out: false, time: '11:52' },
        ],
      },
      {
        id: 4, name: 'Max Volkov', handle: '@mvolkov', isGroup: false, online: true, tint: '#9B6CF2',
        time: '10:07', unread: 0, pinned: false, muted: false,
        messages: [
          { text: 'How is the latency on the new DC?', out: false, time: '10:02' },
          { text: 'Ping is 42 ms from Moscow, solid', out: false, time: '10:07' },
          { text: 'Upload stays green even on LTE.', out: true, time: '10:08' },
        ],
      },
      {
        id: 5, name: 'Kira Sokolova', handle: '@kira', isGroup: false, online: false, tint: '#2AB7CA',
        time: 'Yesterday', unread: 0, pinned: false, muted: true,
        messages: [
          { text: 'Can we get folders on the main screen like the Qt dashboard?', out: false, time: '18:20' },
          { text: 'Already there — All, Unread, Groups, Personal.', out: true, time: '18:26' },
          { text: 'You: the folder tabs are in', out: true, time: '18:27' },
        ],
      },
      {
        id: 6, name: 'Dev Ops', handle: '@devops', isGroup: true, online: false, tint: '#E7B55A',
        time: 'Yesterday', unread: 0, pinned: false, muted: false,
        messages: [
          { text: 'Build 2609 uploaded to TestFlight', out: false, time: '21:02' },
          { text: 'Notes: Syncgram display name, new icon set, syncgram:// scheme.', out: false, time: '21:02' },
          { text: 'Nice. Waiting on review now.', out: true, time: '21:10' },
        ],
      },
    ];
  }

  const state = {
    tab: 'chats',
    folder: 0,
    search: '',
    chatId: null,
    accent: 0,
    toasts: [],
    chats: seedChats(),
    syncEnabled: true,
    notificationsEnabled: true,
    hapticsEnabled: true,
    animationsEnabled: true,
    autoDownloadEnabled: false,
    roundVideosEnabled: false,
    saveGalleryEnabled: false,
    ping: 42,
    messagesSynced: 128406,
    activeSessions: 3,
    uptime: 903420,
    draft: '',
    typingChatId: null,
    replyIdx: 0,
    animFrom: 0,
  };

  // ───────────────────────── dom + helpers ─────────────────────────

  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  const screen = $('.screen');
  const page = $('#page');
  const tabbar = $('#tabbar');
  const toastsEl = $('#toasts');
  const chatEl = $('#chat');

  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const group = (n) => String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
  const initials = (name) => name.split(' ').slice(0, 2).map((w) => w[0]).join('').toUpperCase();
  const buzz = (ms = 8) => { if (state.hapticsEnabled && navigator.vibrate) { try { navigator.vibrate(ms); } catch (_) {} } };
  const hexA = (hex, a) => {
    const h = hex.replace('#', '');
    const n = parseInt(h.length === 3 ? h.split('').map((c) => c + c).join('') : h, 16);
    return `rgba(${(n >> 16) & 255}, ${(n >> 8) & 255}, ${n & 255}, ${a})`;
  };
  const cssVar = (name) => getComputedStyle(screen).getPropertyValue(name).trim();

  function uptimeText(total = state.uptime) {
    const d = Math.floor(total / 86400);
    const h = Math.floor((total % 86400) / 3600);
    const m = Math.floor((total % 3600) / 60);
    return d > 0 ? `${d}d ${h}h ${m}m` : `${h}h ${m}m`;
  }

  function previewOf(c) {
    const last = c.messages[c.messages.length - 1];
    if (!last) return '';
    return (last.out ? 'You: ' : '') + last.text;
  }

  function filteredChats() {
    const q = state.search.trim().toLowerCase();
    return state.chats.filter((c) => {
      let ok = true;
      if (state.folder === 1) ok = c.unread > 0;
      if (state.folder === 2) ok = c.isGroup;
      if (state.folder === 3) ok = !c.isGroup;
      if (!ok) return false;
      if (!q) return true;
      return c.name.toLowerCase().includes(q) || c.handle.toLowerCase().includes(q) || previewOf(c).toLowerCase().includes(q);
    });
  }

  function unreadTotal() {
    return state.chats.reduce((sum, c) => sum + c.unread, 0);
  }

  function applyAccent() {
    const a = ACCENTS[state.accent];
    screen.style.setProperty('--accent', a.accent);
    screen.style.setProperty('--accent-hover', a.hover);
    screen.style.setProperty('--accent-soft', a.soft);
    screen.style.setProperty('--bubble', a.bubble);
    screen.style.setProperty('--sw', a.accent);
  }

  // ───────────────────────── toasts ─────────────────────────

  let toastSeq = 0;
  const toastTimers = new Map();

  function toastMarkup(t) {
    const icon = t.kind === 'success' ? ICONS.checkSmall : t.kind === 'error' ? ICONS.warn : ICONS.bolt;
    return `<div class="toast ${t.kind}" data-toast="${t.id}" role="status"><span class="chip">${icon}</span><span class="text">${esc(t.text)}</span></div>`;
  }

  function showToast(text, kind = 'info') {
    const toast = { id: ++toastSeq, text, kind };
    while (state.toasts.length >= 3) {
      const old = state.toasts.shift();
      clearTimeout(toastTimers.get(old.id));
      toastTimers.delete(old.id);
      const el = toastsEl.querySelector(`[data-toast="${old.id}"]`);
      if (el) el.remove();
    }
    state.toasts.push(toast);
    toastsEl.insertAdjacentHTML('beforeend', toastMarkup(toast));

    const hide = () => {
      toastTimers.delete(toast.id);
      state.toasts = state.toasts.filter((t) => t.id !== toast.id);
      const el = toastsEl.querySelector(`[data-toast="${toast.id}"]`);
      if (!el) return;
      if (!state.animationsEnabled) { el.remove(); return; }
      el.classList.add('out');
      setTimeout(() => el.remove(), 200);
    };
    // Toast.qml auto-hide: 3000 ms.
    toastTimers.set(toast.id, setTimeout(hide, 3000));
  }

  // ───────────────────────── tab bar ─────────────────────────

  function renderTabBar() {
    const unread = unreadTotal();
    tabbar.innerHTML = TABS.map((tab) => {
      const on = state.tab === tab.id;
      return `<button class="tab ${on ? 'on' : ''}" data-tab="${tab.id}" aria-pressed="${on}">
        ${tab.icon}
        <span>${tab.title}</span>
        ${tab.id === 'chats' && unread > 0 ? `<span class="badge">${unread}</span>` : ''}
      </button>`;
    }).join('');
  }

  // ───────────────────────── chats page ─────────────────────────

  function stripMarkup() {
    const on = state.syncEnabled;
    return `<div class="card strip ${on ? '' : 'paused'}">
      <span class="pulse ${on ? '' : 'warn off'}"><i></i></span>
      <div class="txt"><b>${on ? 'Connected' : 'Sync paused'}</b><span>${on ? 'MTProto bridge · TLS 1.3' : 'Tap Sync to resume'}</span></div>
      <canvas class="wave ${on ? '' : 'off'}" data-wave="strip" data-amp="8"></canvas>
      <span class="ping"><span data-bind="ping">${state.ping}</span> ms</span>
    </div>`;
  }

  function rowMarkup(c) {
    const unread = c.unread > 0;
    return `<button class="row ${unread ? 'unread' : ''}" data-action="open-chat" data-id="${c.id}">
      <span class="avatar" style="--tint:${c.tint}">${esc(initials(c.name))}${c.online ? '<span class="on"></span>' : ''}</span>
      <span class="body">
        <span class="line1">
          <span class="name">${esc(c.name)}</span>
          ${c.isGroup ? `<span class="muted-ico">${ICONS.group}</span>` : ''}
          ${c.muted ? `<span class="muted-ico">${ICONS.mute}</span>` : ''}
          <span class="push"></span>
          ${c.pinned ? `<span class="pin">${ICONS.pin}</span>` : ''}
          <span class="time">${esc(c.time)}</span>
        </span>
        <span class="line2">
          <span class="preview">${esc(previewOf(c))}</span>
          ${unread ? `<span class="count ${c.muted ? 'muted-count' : ''}">${c.unread}</span>` : ''}
        </span>
      </span>
    </button>`;
  }

  function listZoneMarkup() {
    const list = filteredChats();
    const title = FOLDERS[state.folder];
    return `<div class="caprow" style="padding:14px 20px 8px">
        <p class="cap">${state.folder === 0 ? 'All chats' : esc(title)}</p>
        <p class="cap">${list.length} shown · ${unreadTotal()} unread</p>
      </div>
      ${list.length === 0
        ? `<div class="empty">${ICONS.search}<b>Nothing here</b><span>No chats match this folder or search.</span></div>`
        : `<div class="chatlist">${list.map(rowMarkup).join('')}</div>`}`;
  }

  function chatsPageMarkup() {
    return `<div class="hdr">
        <div class="appmark">${ICONS.paperplane}</div>
        <div><h1>Syncgram</h1><p>Syncthekey edition · 2.6.9</p></div>
        <span class="spacer"></span>
        <button class="iconbtn" data-action="compose" aria-label="New chat">${ICONS.compose}</button>
      </div>
      <div class="chats-top">
        ${stripMarkup()}
        <div class="field" data-field>
          ${ICONS.search}
          <input id="search-input" type="text" placeholder="Search chats" autocomplete="off" spellcheck="false" value="${esc(state.search)}" aria-label="Search chats">
        </div>
        <div class="chips">
          ${FOLDERS.map((f, i) => `<button class="chip ${state.folder === i ? 'on' : ''}" data-action="folder" data-i="${i}">${f}</button>`).join('')}
        </div>
      </div>
      <div id="list-zone">${listZoneMarkup()}</div>`;
  }

  // ───────────────────────── chat overlay ─────────────────────────

  ICONS.smile = stroke('<circle cx="12" cy="12" r="9"/><path d="M8.3 14.2a4.6 4.6 0 0 0 7.4 0"/><path d="M9 9.6v.3"/><path d="M15 9.6v.3"/>', 'stroke-width="1.7"');

  let replyTimer = null;

  function nowTime() {
    const d = new Date();
    return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
  }

  function chatHeaderMarkup(c) {
    let status;
    if (state.typingChatId === c.id) {
      const letters = 'typing…'.split('').map((ch, i) =>
        `<span style="animation-delay:${i * 70}ms">${ch === ' ' ? '&nbsp;' : esc(ch)}</span>`).join('');
      status = `<div class="status"><span class="wavetext" aria-label="typing">${letters}</span></div>`;
    } else if (c.isGroup) {
      status = `<div class="status">${c.messages.length} messages · group</div>`;
    } else {
      status = `<div class="status ${c.online ? 'online' : ''}">${c.online ? 'online' : 'last seen recently'}</div>`;
    }
    return `<div class="chat-hdr">
      <button class="iconbtn back" data-action="close-chat" aria-label="Back">${ICONS.back}</button>
      <span class="avatar" style="--tint:${c.tint}">${esc(initials(c.name))}${c.online ? '<span class="on"></span>' : ''}</span>
      <div class="who"><div class="name">${esc(c.name)}</div>${status}</div>
      <button class="iconbtn" data-action="chat-info" aria-label="Chat info">${ICONS.info}</button>
    </div>`;
  }

  function msgMarkup(m, i) {
    const style = i < state.animFrom ? ' style="animation:none"' : '';
    return `<div class="msg ${m.out ? 'out' : ''}"${style}>
      <div class="text">${esc(m.text)}</div>
      <div class="meta"><span>${esc(m.time)}</span>${m.out ? ICONS.checkSmall : ''}</div>
    </div>`;
  }

  function renderChat(opts = {}) {
    const c = state.chats.find((x) => x.id === state.chatId);
    if (!c) return;
    const parts = [`<div class="day">Today</div>`];
    c.messages.forEach((m, i) => parts.push(msgMarkup(m, i)));
    if (state.typingChatId === c.id) {
      parts.push(`<div class="msg typing" style="animation:none"><i></i><i></i><i></i></div>`);
    }
    const canSend = state.draft.trim().length > 0;
    chatEl.innerHTML = `${chatHeaderMarkup(c)}
      <div class="msgs" id="msgs">${parts.join('')}</div>
      <div class="composer">
        <div class="field" data-field>
          ${ICONS.smile}
          <input id="composer-input" type="text" placeholder="Message" autocomplete="off" value="${esc(state.draft)}" aria-label="Message">
        </div>
        <button class="send" data-action="send" aria-label="Send" ${canSend ? '' : 'disabled'}>${ICONS.send}</button>
      </div>`;
    const box = $('#msgs', chatEl);
    if (box) box.scrollTop = box.scrollHeight;
    if (opts.focus) {
      const input = $('#composer-input', chatEl);
      if (input) {
        input.focus();
        try { input.setSelectionRange(input.value.length, input.value.length); } catch (_) {}
      }
    }
  }

  function openChat(id) {
    const c = state.chats.find((x) => x.id === id);
    if (!c) return;
    state.chatId = id;
    state.draft = '';
    state.animFrom = c.messages.length;
    state.typingChatId = null;
    if (c.unread > 0) c.unread = 0;
    renderTabBar();
    renderPage();
    renderChat();
    chatEl.setAttribute('aria-hidden', 'false');
    screen.classList.add('chat-open');
    void chatEl.offsetWidth;
    chatEl.classList.add('open');
  }

  function closeChat() {
    if (!state.chatId) return;
    chatEl.classList.remove('open');
    chatEl.setAttribute('aria-hidden', 'true');
    screen.classList.remove('chat-open');
    clearTimeout(replyTimer);
    state.typingChatId = null;
    state.draft = '';
    state.chatId = null;
    setTimeout(() => {
      if (state.chatId === null) chatEl.innerHTML = '';
    }, 300);
  }

  function sendMessage() {
    const text = state.draft.trim();
    const c = state.chats.find((x) => x.id === state.chatId);
    if (!text || !c) return;
    state.animFrom = c.messages.length;
    c.messages.push({ text, out: true, time: nowTime() });
    state.draft = '';
    state.typingChatId = c.id;
    buzz(10);
    clearTimeout(replyTimer);
    renderChat({ focus: true });
    replyTimer = setTimeout(() => {
      state.typingChatId = null;
      if (state.chatId !== c.id) return;
      state.animFrom = c.messages.length;
      c.messages.push({ text: REPLIES[state.replyIdx++ % REPLIES.length], out: false, time: nowTime() });
      renderChat({ focus: true });
      renderTabBar();
    }, 1400);
  }

  // ───────────────────────── sync page ─────────────────────────

  function statCard(icon, title, value, suffix = '') {
    return `<div class="card stat">
      <div class="top"><span class="ico">${icon}</span><span>${esc(title)}</span></div>
      <div class="val" data-countup="${value}" data-suffix="${esc(suffix)}">${group(value)}${esc(suffix)}</div>
    </div>`;
  }

  function statTextCard(icon, title, text) {
    return `<div class="card stat">
      <div class="top"><span class="ico">${icon}</span><span>${esc(title)}</span></div>
      <div class="val val-text">${esc(text)}</div>
    </div>`;
  }

  function lrowSwitch(title, subtitle, key, on) {
    return `<div class="lrow">
      <div class="txt"><b>${esc(title)}</b><span>${esc(subtitle)}</span></div>
      <button class="switch ${on ? 'on' : ''}" role="switch" aria-checked="${on}" aria-label="${esc(title)}" data-action="toggle" data-key="${key}"><span class="knob"></span></button>
    </div>`;
  }

  function deviceRow(live, name, detail) {
    return `<div class="lrow">
      <span class="dev-ico ${live ? 'live' : ''}">${live ? ICONS.phone : ICONS.laptop}</span>
      <div class="txt"><b>${esc(name)}</b><span>${detail}</span></div>
      ${live ? `<span class="pulse sm"><i></i></span>` : `<span class="off">offline</span>`}
    </div>`;
  }

  function heroMarkup() {
    const on = state.syncEnabled;
    return `<div class="card hero ${on ? '' : 'paused'}">
      <div class="hero-top">
        <span class="pulse ${on ? '' : 'warn off'}"><i></i></span>
        <div class="txt"><b>${on ? 'Bridge online' : 'Bridge paused'}</b><span>${on ? 'Syncgram · MTProto 2.0' : 'Toggle background sync to reconnect'}</span></div>
        <div class="ping ${on ? '' : 'paused'}"><span data-bind="ping">${state.ping}</span><small>ms</small></div>
      </div>
      <canvas class="wave ${on ? '' : 'off'}" data-wave="hero" data-amp="18"></canvas>
      <div class="tags">
        <span class="tag">DC 2 · Amsterdam</span>
        <span class="tag">TLS 1.3</span>
        <span class="uptime">up <span data-bind="uptime">${uptimeText()}</span></span>
      </div>
    </div>`;
  }

  function syncPageMarkup() {
    return `<div class="wrap">
      <div class="page-hdr"><h1>Sync</h1><p>Syncthekey dashboard · live bridge</p></div>
      <div class="sync-head">
        ${heroMarkup()}
        <p class="cap">Overview</p>
        <div class="grid2">
          ${statCard(ICONS.swap, 'Messages synced', state.messagesSynced)}
          ${statCard(ICONS.devices, 'Active sessions', state.activeSessions)}
          ${statCard(ICONS.wifi, 'Average ping', state.ping, ' ms')}
          ${statTextCard(ICONS.clock, 'Uptime', uptimeText())}
        </div>
      </div>
      <div class="sync-tail">
        <p class="cap">Quick actions</p>
        <div class="actions">
          <button class="btn primary" data-action="ping-all">${ICONS.bolt}Ping all</button>
          <button class="btn" data-action="speed-test">${ICONS.gauge}Speed test</button>
        </div>
        <p class="cap">Session</p>
        <div class="card">
          ${lrowSwitch('Background sync', 'Keep the bridge alive while idle', 'syncEnabled', state.syncEnabled)}
          ${lrowSwitch('Push notifications', 'Deliver new messages instantly', 'notificationsEnabled', state.notificationsEnabled)}
          ${lrowSwitch('Round videos', 'Record and send circular messages', 'roundVideosEnabled', state.roundVideosEnabled)}
        </div>
        <p class="cap">Connected devices</p>
        <div class="card">
          ${deviceRow(true, 'iPhone 16 Pro', `this device · <span data-bind="device-ping">${state.ping} ms</span>`)}
          ${deviceRow(false, 'MacBook Air', 'Moscow · active 2 h ago')}
          ${deviceRow(false, 'iPad mini', 'Berlin · active yesterday')}
        </div>
        <div class="stretch">
          <button class="btn danger" data-action="terminate">${ICONS.power}Terminate all other sessions</button>
        </div>
      </div>
    </div>`;
  }

  // ───────────────────────── settings page ─────────────────────────

  function settingsPageMarkup() {
    return `<div class="wrap">
      <div class="page-hdr"><h1>Settings</h1><p>Appearance · behaviour · about</p></div>
      <p class="cap">Appearance</p>
      <div class="card accent-card">
        <div class="accent-head">
          <div class="txt"><b>Accent color</b><span>${ACCENTS[state.accent].name}</span></div>
          <span class="dot"></span>
        </div>
        <div class="swatches">
          ${ACCENTS.map((a, i) => {
            const on = state.accent === i;
            return `<button class="swatch ${on ? 'on' : ''}" style="background:${a.accent};--sw:${a.accent}" data-action="accent" data-i="${i}" aria-label="${a.name}" aria-pressed="${on}">${on ? ICONS.check : ''}</button>`;
          }).join('')}
        </div>
      </div>
      <p class="cap">Behaviour</p>
      <div class="card">
        ${lrowSwitch('Haptic feedback', 'Light tap on buttons, success on send', 'hapticsEnabled', state.hapticsEnabled)}
        ${lrowSwitch('In-app animations', 'Toast slides and ease timing', 'animationsEnabled', state.animationsEnabled)}
        ${lrowSwitch('Auto-download media', 'Photos and videos on Wi-Fi only', 'autoDownloadEnabled', state.autoDownloadEnabled)}
        ${lrowSwitch('Save to gallery', 'Keep received media in Photos', 'saveGalleryEnabled', state.saveGalleryEnabled)}
      </div>
      <p class="cap">Toast lab</p>
      <div class="card pad stack gap8">
        <button class="btn primary block" data-action="toast-info">${ICONS.bolt}Show info toast</button>
        <button class="btn block" data-action="toast-success">${ICONS.check}Show success toast</button>
        <button class="btn block" data-action="toast-error">${ICONS.warn}Show error toast</button>
      </div>
      <p class="cap">About</p>
      <div class="card about">
        <div class="about-head">
          <div class="appmark lg">${ICONS.paperplane}</div>
          <div class="txt"><b>Syncgram</b><span>Version 2.6.9 · build 2609</span><em>Syncthekey edition</em></div>
        </div>
        <div class="div"></div>
        <div class="irow"><span>Channel</span><b>@syncgram</b></div>
        <div class="irow"><span>Theme</span><b>Syncgram Night</b></div>
        <div class="irow"><span>Engine</span><b>Telegram-iOS fork · Bazel</b></div>
        <div class="irow"><span>Bundle</span><b>app.syncgram</b></div>
        <p class="note">Palette and motion ported 1:1 from Syncthekey's Theme.qml.</p>
      </div>
      <button class="btn block danger" data-action="logout">Log out</button>
    </div>`;
  }

  // ───────────────────────── page rendering ─────────────────────────

  function pageMarkup() {
    switch (state.tab) {
      case 'sync': return syncPageMarkup();
      case 'settings': return settingsPageMarkup();
      default: return chatsPageMarkup();
    }
  }

  function renderPage(opts = {}) {
    page.innerHTML = pageMarkup();
    page.scrollTop = 0;
    if (opts.animate) {
      page.classList.remove('page-enter');
      void page.offsetWidth;
      page.classList.add('page-enter');
    }
  }

  // Dashboard.qml: page reveal 240 ms OutCubic, counters count up 480 ms.
  function runSyncIntro() {
    const head = $('.sync-head', page);
    const tail = $('.sync-tail', page);
    if (head) head.classList.add('sync-reveal');
    if (tail) {
      tail.classList.add('sync-reveal');
      tail.style.transitionDelay = '70ms';
    }
    void page.offsetWidth;
    requestAnimationFrame(() => {
      if (head) head.classList.remove('sync-reveal');
      if (tail) tail.classList.remove('sync-reveal');
      setTimeout(() => { if (tail) tail.style.transitionDelay = ''; }, 420);
    });

    const instant = !state.animationsEnabled || screen.classList.contains('no-anim');
    $$('[data-countup]', page).forEach((el) => {
      const target = Number(el.dataset.countup) || 0;
      const suffix = el.dataset.suffix || '';
      if (instant) {
        el.textContent = group(target) + suffix;
        return;
      }
      el.textContent = '0' + suffix;
      const start = performance.now();
      const dur = 480;
      const tick = (now) => {
        const p = Math.min(1, (now - start) / dur);
        const eased = 1 - Math.pow(1 - p, 3);
        el.textContent = group(target * eased) + suffix;
        if (p < 1) requestAnimationFrame(tick);
      };
      requestAnimationFrame(tick);
    });
  }

  function switchTab(tab) {
    if (state.tab === tab) return;
    if (state.chatId) closeChat();
    state.tab = tab;
    state.draft = '';
    buzz(6);
    renderTabBar();
    renderPage({ animate: true });
    if (tab === 'sync') runSyncIntro();
  }

  function updateLiveNodes() {
    $$('[data-bind="ping"]').forEach((el) => { el.textContent = state.ping; });
    $$('[data-bind="uptime"]').forEach((el) => { el.textContent = uptimeText(); });
    $$('[data-bind="device-ping"]').forEach((el) => { el.textContent = `${state.ping} ms`; });
  }

  // ───────────────────────── events ─────────────────────────

  screen.addEventListener('click', (e) => {
    const tabBtn = e.target.closest('[data-tab]');
    if (tabBtn) { switchTab(tabBtn.dataset.tab); return; }

    const btn = e.target.closest('[data-action]');
    if (!btn) return;

    switch (btn.dataset.action) {
      case 'compose':
        buzz();
        showToast('New chat composer lives in the full fork', 'info');
        break;
      case 'folder': {
        const i = Number(btn.dataset.i);
        if (state.folder === i) break;
        buzz(6);
        state.folder = i;
        renderPage();
        break;
      }
      case 'open-chat':
        buzz(6);
        openChat(Number(btn.dataset.id));
        break;
      case 'close-chat':
        buzz(6);
        closeChat();
        break;
      case 'chat-info': {
        buzz(6);
        const c = state.chats.find((x) => x.id === state.chatId);
        if (c) showToast(c.handle, 'info');
        break;
      }
      case 'send':
        sendMessage();
        break;
      case 'accent': {
        const i = Number(btn.dataset.i);
        if (i === state.accent) break;
        state.accent = i;
        applyAccent();
        buzz(8);
        renderPage();
        showToast(`Accent set to ${ACCENTS[i].name}`, 'success');
        break;
      }
      case 'toggle': {
        const key = btn.dataset.key;
        if (!(key in state)) break;
        state[key] = !state[key];
        buzz(6);
        applyAccent();
        if (key === 'animationsEnabled') {
          screen.classList.toggle('no-anim', !state.animationsEnabled);
        }
        renderPage();
        if (key === 'syncEnabled') {
          showToast(state.syncEnabled ? 'Background sync resumed' : 'Background sync paused', state.syncEnabled ? 'success' : 'info');
        }
        break;
      }
      case 'ping-all': {
        state.ping = 28 + Math.floor(Math.random() * 19);
        buzz();
        renderPage();
        updateLiveNodes();
        showToast(`All sessions answered in ${state.ping} ms`, 'success');
        break;
      }
      case 'speed-test':
        buzz();
        showToast('Download 94.2 Mbps · upload 38.6 Mbps', 'info');
        break;
      case 'terminate':
        buzz(14);
        showToast('Session terminated — other devices stay online', 'error');
        break;
      case 'toast-info':
        buzz();
        showToast('Bridge is up to date', 'info');
        break;
      case 'toast-success':
        buzz();
        showToast('Message delivered to Syncgram', 'success');
        break;
      case 'toast-error':
        buzz();
        showToast('Upload failed — check the connection', 'error');
        break;
      case 'logout':
        buzz();
        showToast('Logged out — local demo, nothing was sent', 'error');
        break;
      default:
        break;
    }
  });

  screen.addEventListener('input', (e) => {
    const t = e.target;
    if (t.id === 'search-input') {
      state.search = t.value;
      const zone = $('#list-zone', page);
      if (zone) zone.innerHTML = listZoneMarkup();
    } else if (t.id === 'composer-input') {
      state.draft = t.value;
      const sendBtn = $('.send', chatEl);
      if (sendBtn) sendBtn.disabled = state.draft.trim().length === 0;
    }
  });

  screen.addEventListener('focusin', (e) => {
    const field = e.target.closest ? e.target.closest('.field') : null;
    if (field) field.classList.add('focus');
  });

  screen.addEventListener('focusout', (e) => {
    const field = e.target.closest ? e.target.closest('.field') : null;
    if (field) field.classList.remove('focus');
  });

  screen.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && state.chatId) {
      closeChat();
      return;
    }
    if (e.key === 'Enter' && e.target.id === 'composer-input') {
      e.preventDefault();
      sendMessage();
    } else if (e.key === 'Enter' && e.target.id === 'search-input') {
      e.preventDefault();
      e.target.blur();
    }
  });

  // ───────────────────────── live ticker ─────────────────────────

  setInterval(() => {
    state.uptime += 1;
    if (state.syncEnabled) {
      const jitter = Math.floor(Math.random() * 9) - 4;
      state.ping = Math.min(96, Math.max(18, state.ping + jitter));
      if (state.ping < 30 || state.ping > 70) state.ping = 42 + jitter;
    }
    updateLiveNodes();
  }, 1000);

  // ───────────────────────── waveform canvases ─────────────────────────

  function hexToRgb(hex) {
    let h = String(hex).replace('#', '').trim();
    if (h.length === 3) h = h.split('').map((c) => c + c).join('');
    const n = parseInt(h, 16);
    if (Number.isNaN(n)) return '78, 108, 236';
    return `${(n >> 16) & 255}, ${(n >> 8) & 255}, ${n & 255}`;
  }

  function drawWaves(now) {
    const t = now / 1000;
    const accent = cssVar('--accent') || '#4E6CEC';
    const dim = cssVar('--dim') || '#5C6472';
    const active = state.syncEnabled;

    for (const canvas of $$('canvas[data-wave]')) {
      const rect = canvas.getBoundingClientRect();
      if (rect.width < 2 || rect.height < 2) continue;
      const dpr = Math.min(2, window.devicePixelRatio || 1);
      const w = rect.width;
      const h = rect.height;
      const bw = Math.round(w * dpr);
      const bh = Math.round(h * dpr);
      if (canvas.width !== bw || canvas.height !== bh) {
        canvas.width = bw;
        canvas.height = bh;
      }
      const ctx = canvas.getContext('2d');
      if (!ctx) continue;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      ctx.clearRect(0, 0, w, h);

      const amp = Number(canvas.dataset.amp || 12) * (active ? 1 : 0.15);
      const rgb = hexToRgb(active ? accent : dim);
      const tt = state.animationsEnabled ? t : 0;
      const grad = ctx.createLinearGradient(0, 0, w, 0);
      grad.addColorStop(0, `rgba(${rgb}, 0)`);
      grad.addColorStop(0.5, `rgba(${rgb}, 1)`);
      grad.addColorStop(1, `rgba(${rgb}, 0)`);
      ctx.strokeStyle = grad;
      ctx.lineWidth = 2;
      ctx.lineCap = 'round';
      ctx.lineJoin = 'round';
      ctx.beginPath();
      const mid = h / 2;
      const steps = 64;
      for (let i = 0; i <= steps; i++) {
        const x = (w * i) / steps;
        const p = (i / steps) * Math.PI * 2;
        const env = 0.35 + 0.65 * Math.abs(Math.sin(p * 0.5 + tt * 0.9));
        const y = mid + Math.sin(p * 3 - tt * 5.2) * env * amp;
        if (i === 0) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      }
      ctx.stroke();
    }
  }

  function waveLoop(now) {
    drawWaves(now);
    requestAnimationFrame(waveLoop);
  }

  // ───────────────────────── palette panel + init ─────────────────────────

  function renderPalette() {
    const el = $('#palette');
    if (!el) return;
    el.innerHTML = PALETTE.map(([name, hex]) =>
      `<div class="sw"><i style="background:${hex}"></i><b>${name}</b><em>${hex}</em></div>`).join('');
  }

  // Deep links for QA/screenshots: ?tab=sync|settings|chats&accent=0..3&folder=0..3&chat=ID&toast=info|success|error
  function applyQuery() {
    const q = new URLSearchParams(location.search);
    const tab = q.get('tab');
    if (tab && TABS.some((t) => t.id === tab)) state.tab = tab;
    const accent = Number(q.get('accent'));
    if (Number.isInteger(accent) && ACCENTS[accent]) state.accent = accent;
    const folder = Number(q.get('folder'));
    if (Number.isInteger(folder) && FOLDERS[folder]) state.folder = folder;
    return q;
  }

  const query = applyQuery();
  const hasDeepLink = query.has('chat') || query.has('toast');
  if (hasDeepLink) screen.classList.add('no-anim');

  renderPalette();
  applyAccent();
  renderTabBar();
  renderPage({ animate: false });
  updateLiveNodes();
  requestAnimationFrame(waveLoop);

  if (state.tab === 'sync') runSyncIntro();

  const chatParam = Number(query.get('chat'));
  if (Number.isInteger(chatParam) && chatParam > 0) {
    openChat(chatParam);
  }

  const toastParam = query.get('toast');
  if (toastParam === 'info' || toastParam === 'success' || toastParam === 'error') {
    const msg = toastParam === 'success'
      ? 'Message delivered to Syncgram'
      : toastParam === 'error'
        ? 'Upload failed — check the connection'
        : 'Bridge is up to date';
    showToast(msg, toastParam);
  }

  if (hasDeepLink) {
    // Screenshot/QA deep links paint their target state instantly; hand the
    // motion system back once the first frames are on screen.
    setTimeout(() => {
      screen.classList.toggle('no-anim', !state.animationsEnabled);
    }, 1200);
  }
})();
