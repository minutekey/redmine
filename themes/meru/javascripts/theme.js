/* Meru theme: AppNavigation drawer behind a hamburger, and the VDataTable
 * footer for paginated lists. Shared by the meru-* variants. */
(function () {
  'use strict';

  var SVG_NS = 'http://www.w3.org/2000/svg';
  var root = document.documentElement;
  root.classList.add('meru-js');

  function spriteUrl() {
    var use = document.querySelector('svg.icon-svg use[href*="icons"]');
    return use ? use.getAttribute('href').split('#')[0] : null;
  }

  function strokeIcon(paths) {
    var svg = document.createElementNS(SVG_NS, 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    svg.setAttribute('aria-hidden', 'true');
    svg.setAttribute('class', 'meru-icon');
    paths.forEach(function (d) {
      var p = document.createElementNS(SVG_NS, 'path');
      p.setAttribute('d', d);
      svg.appendChild(p);
    });
    return svg;
  }

  function spriteIcon(sprite, name) {
    var svg = document.createElementNS(SVG_NS, 'svg');
    svg.setAttribute('aria-hidden', 'true');
    svg.setAttribute('class', 'meru-icon');
    var use = document.createElementNS(SVG_NS, 'use');
    use.setAttribute('href', sprite + '#icon--' + name);
    svg.appendChild(use);
    return svg;
  }

  var HOME = ['M5 12H3l9-9 9 9h-2', 'M5 12v7a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-7', 'M9 21v-6a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v6'];
  var BARS = ['M4 6h16', 'M4 12h16', 'M4 18h16'];
  var ICONS = { 'my-page': 'user', projects: 'projects', administration: 'settings', help: 'help' };

  function isCurrent(a) {
    if (a.target === '_blank') return false;
    var here = location.pathname, path = new URL(a.href, location.href).pathname;
    if (path === '/') return here === '/';
    return here === path || here.indexOf(path + '/') === 0;
  }

  function buildDrawer() {
    var bar = document.getElementById('top-menu');
    var list = bar && bar.querySelector('.top-menu__links ul');
    if (!bar || !list || document.getElementById('meru-nav')) return;
    var sprite = spriteUrl();

    var toggle = document.createElement('button');
    toggle.type = 'button';
    toggle.className = 'meru-nav-toggle';
    toggle.setAttribute('aria-label', 'Menu');
    toggle.setAttribute('aria-expanded', 'false');
    toggle.setAttribute('aria-controls', 'meru-nav');
    toggle.appendChild(strokeIcon(BARS));

    var title = document.createElement('a');
    title.className = 'meru-app-title';
    title.href = '/';
    title.textContent = document.title.split(' - ').pop();

    var general = bar.querySelector('.general-menu');
    var h1 = document.querySelector('#header h1');
    if (h1 && h1.textContent.trim() === title.textContent.trim()) title = null;
    var brand = document.createElement('a');
    brand.className = 'meru-brand';
    brand.href = '/';
    var logo = document.createElement('span');
    logo.className = 'meru-brand__hillman';
    logo.setAttribute('role', 'img');
    logo.setAttribute('aria-label', 'Hillman');
    if (title) {
      brand.setAttribute('aria-label', title.textContent + ', Hillman');
      var name = document.createElement('span');
      name.className = 'meru-brand__name';
      name.textContent = title.textContent;
      brand.appendChild(name);
      var divider = document.createElement('span');
      divider.className = 'meru-brand__divider';
      brand.appendChild(divider);
    }
    brand.appendChild(logo);
    general.insertBefore(brand, general.firstChild);
    general.insertBefore(toggle, general.firstChild);

    var scrim = document.createElement('div');
    scrim.className = 'meru-nav-scrim';
    scrim.hidden = true;

    var nav = document.createElement('nav');
    nav.id = 'meru-nav';
    nav.className = 'meru-nav';
    nav.setAttribute('aria-label', 'Main');
    nav.hidden = true;
    var ul = document.createElement('ul');
    Array.prototype.forEach.call(list.querySelectorAll('a'), function (src) {
      var a = src.cloneNode(true);
      a.textContent = '';
      var key = (src.className || '').split(' ')[0];
      if (key === 'home') a.appendChild(strokeIcon(HOME));
      else if (sprite) a.appendChild(spriteIcon(sprite, ICONS[key] || 'list'));
      var label = document.createElement('span');
      label.textContent = src.textContent;
      a.appendChild(label);
      if (isCurrent(src)) a.setAttribute('aria-current', 'page');
      var li = document.createElement('li');
      li.appendChild(a);
      ul.appendChild(li);
    });
    nav.appendChild(ul);
    document.body.appendChild(scrim);
    document.body.appendChild(nav);

    function setOpen(open) {
      nav.hidden = !open;
      scrim.hidden = !open;
      toggle.setAttribute('aria-expanded', String(open));
      document.documentElement.classList.toggle('meru-nav-open', open);
      if (open) {
        var first = nav.querySelector('a');
        if (first) first.focus();
      } else {
        toggle.focus();
      }
    }
    toggle.addEventListener('click', function () { setOpen(nav.hidden); });
    scrim.addEventListener('click', function () { setOpen(false); });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && !nav.hidden) setOpen(false);
    });
  }

  function footerButton(href, label, cls) {
    var el = document.createElement(href ? 'a' : 'span');
    el.className = 'meru-page-btn ' + cls;
    el.setAttribute('aria-label', label);
    el.title = label;
    if (href) el.href = href;
    else el.setAttribute('aria-disabled', 'true');
    return el;
  }

  function buildFooter(pagination) {
    if (pagination.closest('.next-prev-links') || pagination.dataset.meru) return;
    var pages = pagination.querySelector('ul.pages');
    var items = pagination.querySelector('.items');
    if (!pages || !items) return;
    pagination.dataset.meru = '1';

    var nums = Array.prototype.filter.call(pages.querySelectorAll('li'), function (li) {
      return li.classList.contains('page') && !li.classList.contains('next') || li.classList.contains('current');
    });
    var current = pages.querySelector('li.current');
    var firstLi = nums[0], lastLi = nums[nums.length - 1];
    var linkOf = function (li) { var a = li && li.querySelector('a'); return a ? a.href : null; };
    var prev = linkOf(pages.querySelector('li.previous'));
    var next = linkOf(pages.querySelector('li.next'));

    var footer = document.createElement('div');
    footer.className = 'meru-table-footer';

    var perPage = pagination.querySelector('.per-page');
    var left = document.createElement('div');
    left.className = 'meru-table-footer__per-page';
    if (perPage) {
      var label = document.createElement('label');
      var text = (perPage.firstChild && perPage.firstChild.nodeType === 3) ? perPage.firstChild.textContent.replace(/:\s*$/, '').trim() : 'Per page';
      label.textContent = text.replace(/:$/, '') + ':';
      var select = document.createElement('select');
      select.setAttribute('aria-label', text);
      Array.prototype.forEach.call(perPage.querySelectorAll('.selected, a'), function (el) {
        var o = document.createElement('option');
        o.textContent = el.textContent.trim();
        o.value = el.tagName === 'A' ? el.href : '';
        if (el.tagName !== 'A') o.selected = true;
        select.appendChild(o);
      });
      select.addEventListener('change', function () { if (select.value) location.href = select.value; });
      label.appendChild(select);
      left.appendChild(label);
    }

    var info = document.createElement('div');
    info.className = 'meru-table-footer__info';
    var m = items.textContent.match(/\(?\s*([\d,.\s]+)\s*-\s*([\d,.\s]+)\s*\/\s*([\d,.\s]+)\)?/);
    if (m) {
      var total = parseInt(m[3].replace(/\D/g, ''), 10);
      info.textContent = m[1].trim() + '–' + m[2].trim() + ' of ' + total.toLocaleString();
    } else {
      info.textContent = items.textContent.replace(/[()]/g, '');
    }

    var nav = document.createElement('nav');
    nav.className = 'meru-table-footer__pagination';
    nav.setAttribute('aria-label', 'Pagination');
    var atFirst = current && current === firstLi, atLast = current && current === lastLi;
    nav.appendChild(footerButton(atFirst ? null : linkOf(firstLi), 'First page', 'meru-page-btn--first'));
    nav.appendChild(footerButton(prev, 'Previous page', 'meru-page-btn--prev'));
    if (current) {
      var cur = document.createElement('span');
      cur.className = 'meru-table-footer__current';
      cur.textContent = current.textContent.trim() + ' / ' + lastLi.textContent.trim();
      nav.appendChild(cur);
    }
    nav.appendChild(footerButton(next, 'Next page', 'meru-page-btn--next'));
    nav.appendChild(footerButton(atLast ? null : linkOf(lastLi), 'Last page', 'meru-page-btn--last'));

    footer.appendChild(left);
    footer.appendChild(info);
    footer.appendChild(nav);
    pagination.parentNode.insertBefore(footer, pagination);
    pagination.classList.add('meru-replaced');
  }

  function init() {
    try {
      buildDrawer();
      Array.prototype.forEach.call(document.querySelectorAll('span.pagination'), buildFooter);
    } finally {
      root.classList.add('meru-ready');
    }
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
