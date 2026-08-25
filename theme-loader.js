(function () {
  'use strict';

  var version = Date.now();
  var logoUrl = '/themes/my-theme/logo.png?v=' + version;
  var cssUrl = '/themes/my-theme/theme.css?v=' + version;

  function loadCss() {
    if (!document.querySelector('link[data-my-theme="css"]')) {
      var link = document.createElement('link');
      link.rel = 'stylesheet';
      link.href = cssUrl;
      link.dataset.myTheme = 'css';
      document.head.appendChild(link);
    }
  }

  function replaceLogos() {
    document.querySelectorAll('img').forEach(function (img) {
      var src = (img.getAttribute('src') || '').toLowerCase();
      var alt = (img.getAttribute('alt') || '').toLowerCase();
      if (src.includes('logo') || src.includes('pterodactyl') || alt.includes('logo') || alt.includes('pterodactyl')) {
        img.src = logoUrl;
        img.removeAttribute('srcset');
        img.classList.add('my-theme-logo');
      }
    });
  }

  function replaceLoginTitle() {
    var title = document.querySelector('.my-theme-login-title');
    var logo = document.querySelector('img.my-theme-logo');
    var walker = document.createTreeWalker(document.body || document.documentElement, NodeFilter.SHOW_TEXT);
    var node;
    while ((node = walker.nextNode())) {
      if (node.nodeValue && node.nodeValue.trim() === 'Login to Continue') {
        node.nodeValue = 'KIRYO CPANEL';
      }
      if (node.nodeValue && node.nodeValue.trim() === 'KIRYO CPANEL') {
        title = node.parentElement;
        title.textContent = 'KIRYO CPANEL';
        title.classList.add('my-theme-login-title');
        break;
      }
    }
    if (!title && logo && logo.parentElement) {
      title = document.createElement('h1');
      title.textContent = 'KIRYO CPANEL';
      title.className = 'my-theme-login-title';
      logo.parentElement.insertAdjacentElement('afterend', title);
    }
    if (title && logo && logo.parentElement && title !== logo.parentElement.nextElementSibling && !logo.parentElement.contains(title)) {
      logo.parentElement.insertAdjacentElement('afterend', title);
    }
  }

  function enhanceLogin() {
    var titleNode = null;
    var walker = document.createTreeWalker(document.body || document.documentElement, NodeFilter.SHOW_TEXT);
    var node;
    while ((node = walker.nextNode())) {
      var value = node.nodeValue ? node.nodeValue.trim() : '';
      if (value === 'Login to Continue' || value === 'KIRYO CPANEL') {
        titleNode = node.parentElement;
        break;
      }
    }
    var form = document.querySelector('form');
    if (!titleNode && !form) return;
    document.body.classList.add('my-theme-login');
    if (titleNode) {
      titleNode.textContent = 'KIRYO CPANEL';
      titleNode.classList.add('my-theme-login-title');
      var logo = document.querySelector('img.my-theme-logo');
      if (logo && logo.parentElement && !logo.parentElement.contains(titleNode)) {
        logo.parentElement.insertAdjacentElement('afterend', titleNode);
      }
    }
    if (form) {
      form.classList.add('my-theme-login-form');
      if (form.parentElement) form.parentElement.classList.add('my-theme-login-content');
      var card = form.parentElement;
      for (var i = 0; i < 5 && card; i += 1) {
        if (card.clientWidth > 280) {
          card.classList.add('my-theme-login-card');
          break;
        }
        card = card.parentElement;
      }
      form.querySelectorAll('input').forEach(function (input) { input.classList.add('my-theme-login-input'); });
      form.querySelectorAll('button').forEach(function (button) { button.classList.add('my-theme-login-button'); });
    }
  }

  function placeFloatingLogo() {
    if (!document.body) return;
    var oldLogos = document.querySelectorAll('img.my-theme-logo');
    oldLogos.forEach(function (img) {
      img.style.setProperty('display', 'none', 'important');
    });
    var floating = document.querySelector('img.my-theme-floating-logo');
    if (!floating) {
      floating = document.createElement('img');
      floating.className = 'my-theme-floating-logo';
      floating.alt = 'KIRYO CPANEL';
      document.body.appendChild(floating);
    }
    if (floating.src !== logoUrl) floating.src = logoUrl;
  }

  function applyRoot() {
    document.documentElement.style.setProperty('background-image', 'url("/themes/my-theme/background.jpg?v=' + version + '")', 'important');
    if (document.body) {
      document.body.style.setProperty('background-image', 'linear-gradient(rgba(4,5,12,.38), rgba(18,8,38,.38)), url("/themes/my-theme/background.jpg?v=' + version + '")', 'important');
      document.body.style.setProperty('background-size', 'cover', 'important');
      document.body.style.setProperty('background-attachment', 'fixed', 'important');
    }
    var app = document.querySelector('#app');
    if (app) app.style.setProperty('background', 'transparent', 'important');
  }

  function applyTheme() {
    loadCss();
    replaceLogos();
    replaceLoginTitle();
    enhanceLogin();
    placeFloatingLogo();
    applyRoot();
  }

  try { applyTheme(); } catch (error) { console.warn('my-theme loader:', error); }
  window.addEventListener('load', function () {
    try { applyTheme(); } catch (error) { console.warn('my-theme loader:', error); }
  });
  var queued = false;
  function scheduleApply() {
    if (queued) return;
    queued = true;
    window.setTimeout(function () {
      queued = false;
      try { applyTheme(); } catch (error) { console.warn('my-theme loader:', error); }
    }, 80);
  }
  new MutationObserver(scheduleApply).observe(document.documentElement, { childList: true, subtree: true });
})();
