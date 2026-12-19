(function (root, factory) {
  'use strict';
  var api = factory(root);
  if (typeof module === 'object' && module.exports) module.exports = api;
  if (root && root.document) {
    root.RemoraGuide = api;
    api.bootstrap();
  }
})(typeof window !== 'undefined' ? window : null, function (root) {
  'use strict';

  function normalizeText(value) {
    return String(value || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  }

  function resolveGuideTabId(hash, validIds) {
    var requested = String(hash || '').replace(/^#/, '');
    try { requested = decodeURIComponent(requested); } catch (error) { requested = ''; }
    return validIds.indexOf(requested) !== -1 ? requested : (validIds[0] || 'descubre');
  }

  function resolveDistrictTarget(id, validIds) {
    var requested = String(id || '');
    return validIds.indexOf(requested) !== -1 ? requested : '';
  }

  function resolveMapZoomSource(href, imageSrc) {
    return String(href || imageSrc || '');
  }

  function matchesDirectoryCard(card, query, category, district) {
    var textMatches = !query || normalizeText(card.text).indexOf(normalizeText(query)) !== -1;
    var categoryMatches = category === 'todos' || card.category === category;
    var districtMatches = district === 'todos' || card.district === district;
    return textMatches && categoryMatches && districtMatches;
  }

  function getGuide() {
    return root && root.document ? root.document.getElementById('rmGuide') : null;
  }

  function openMapViewer(source, alt) {
    var guide = getGuide();
    if (!guide || !source) return false;
    var viewer = guide.querySelector('#rmMapViewer');
    var image = guide.querySelector('#rmMapViewerImage');
    if (!viewer || !image) return false;
    image.setAttribute('src', source);
    image.setAttribute('alt', alt || 'Mapa ampliado de Rémora');
    viewer.hidden = false;
    guide.classList.add('rm-map-viewer-open');
    var closeButton = viewer.querySelector('[data-close-map-viewer]');
    if (closeButton) closeButton.focus();
    return true;
  }

  function closeMapViewer() {
    var guide = getGuide();
    if (!guide) return false;
    var viewer = guide.querySelector('#rmMapViewer');
    if (!viewer || viewer.hidden) return false;
    viewer.hidden = true;
    guide.classList.remove('rm-map-viewer-open');
    return true;
  }

  function setTheme(guide, theme) {
    var selected = theme === 'dark' ? 'dark' : 'light';
    var button = guide.querySelector('#rmThemeToggle');
    var icon = guide.querySelector('#rmThemeIcon');
    guide.setAttribute('data-theme', selected);
    if (button) button.setAttribute('aria-pressed', String(selected === 'dark'));
    if (icon) icon.textContent = selected === 'dark' ? '☀' : '☾';
    try { root.localStorage.setItem('remora-guide-theme', selected); } catch (error) { /* almacenamiento opcional */ }
  }

  function activateGuideTab(id, updateHash) {
    var guide = getGuide();
    if (!guide) return 'descubre';
    var tabs = Array.prototype.slice.call(guide.querySelectorAll('[data-guide-tab]'));
    var panels = Array.prototype.slice.call(guide.querySelectorAll('[data-guide-panel]'));
    var validIds = panels.map(function (panel) { return panel.getAttribute('data-guide-panel'); });
    var selectedId = validIds.indexOf(id) !== -1 ? id : (validIds[0] || 'descubre');

    tabs.forEach(function (tab) {
      var selected = tab.getAttribute('data-guide-tab') === selectedId;
      tab.setAttribute('aria-selected', String(selected));
      tab.tabIndex = selected ? 0 : -1;
    });
    panels.forEach(function (panel) {
      var selected = panel.getAttribute('data-guide-panel') === selectedId;
      panel.hidden = !selected;
      panel.classList.toggle('is-active', selected);
    });
    if (updateHash && root.history && root.history.pushState) root.history.pushState(null, '', '#' + selectedId);
    return selectedId;
  }

  function applyDirectoryFilters() {
    var guide = getGuide();
    if (!guide) return 0;
    var search = guide.querySelector('#rmDirectorySearch');
    var districtSelect = guide.querySelector('#rmDirectoryDistrict');
    var query = search ? search.value : '';
    var category = guide.getAttribute('data-directory-category') || 'todos';
    var district = districtSelect ? districtSelect.value : 'todos';
    var visible = 0;

    Array.prototype.slice.call(guide.querySelectorAll('.rm-place')).forEach(function (element) {
      var card = {
        category: element.getAttribute('data-category') || '',
        district: element.getAttribute('data-district') || '',
        text: (element.getAttribute('data-search') || '') + ' ' + element.textContent
      };
      var show = matchesDirectoryCard(card, query, category, district);
      element.hidden = !show;
      element.classList.toggle('rm-filtered-out', !show);
      if (show) visible += 1;
    });

    var empty = guide.querySelector('#rmDirectoryEmpty');
    if (empty) empty.hidden = visible !== 0;
    return visible;
  }

  function prepareImages(guide) {
    Array.prototype.slice.call(guide.querySelectorAll('img')).forEach(function (image) {
      image.addEventListener('error', function () {
        var container = image.closest ? image.closest('figure') : image.parentNode;
        if (container) container.classList.add('rm-image-failed');
      });
    });
  }

  function initRemoraGuide() {
    var guide = getGuide();
    if (!guide || guide.getAttribute('data-initialized') === 'true') return;
    guide.setAttribute('data-initialized', 'true');
    guide.classList.add('rm-js');

    var tabs = Array.prototype.slice.call(guide.querySelectorAll('[data-guide-tab]'));
    var ids = tabs.map(function (tab) { return tab.getAttribute('data-guide-tab'); });
    var initialId = resolveGuideTabId(root.location ? root.location.hash : '', ids);
    activateGuideTab(initialId, false);

    tabs.forEach(function (tab, index) {
      tab.addEventListener('click', function (event) {
        event.preventDefault();
        activateGuideTab(tab.getAttribute('data-guide-tab'), true);
        guide.scrollIntoView({ behavior: 'smooth', block: 'start' });
      });
      tab.addEventListener('keydown', function (event) {
        var next = index;
        if (event.key === 'ArrowRight') next = (index + 1) % tabs.length;
        if (event.key === 'ArrowLeft') next = (index - 1 + tabs.length) % tabs.length;
        if (event.key === 'Home') next = 0;
        if (event.key === 'End') next = tabs.length - 1;
        if (next !== index) {
          event.preventDefault();
          tabs[next].focus();
          activateGuideTab(tabs[next].getAttribute('data-guide-tab'), true);
        }
      });
    });

    Array.prototype.slice.call(guide.querySelectorAll('[data-open-guide-tab]')).forEach(function (link) {
      link.addEventListener('click', function (event) {
        event.preventDefault();
        activateGuideTab(link.getAttribute('data-open-guide-tab'), true);
        guide.scrollIntoView({ behavior: 'smooth', block: 'start' });
      });
    });

    var districtIds = Array.prototype.slice.call(guide.querySelectorAll('.rm-district-card[id]')).map(function (card) {
      return card.getAttribute('id');
    });
    Array.prototype.slice.call(guide.querySelectorAll('[data-open-district]')).forEach(function (link) {
      link.addEventListener('click', function (event) {
        var targetId = resolveDistrictTarget(link.getAttribute('data-open-district'), districtIds);
        if (!targetId) return;
        event.preventDefault();
        activateGuideTab('territorio', true);
        var target = guide.querySelector('#' + targetId);
        if (!target) return;
        var scrollToDistrict = function () {
          target.scrollIntoView({ behavior: 'smooth', block: 'start' });
        };
        if (root.requestAnimationFrame) root.requestAnimationFrame(scrollToDistrict);
        else root.setTimeout(scrollToDistrict, 0);
      });
    });

    Array.prototype.slice.call(guide.querySelectorAll('[data-map-zoom]')).forEach(function (link) {
      link.addEventListener('click', function (event) {
        var preview = link.querySelector('img');
        var source = resolveMapZoomSource(link.getAttribute('href'), preview ? preview.getAttribute('src') : '');
        if (!source) return;
        event.preventDefault();
        openMapViewer(source, preview ? preview.getAttribute('alt') : 'Mapa ampliado de Rémora');
      });
    });
    var mapViewer = guide.querySelector('#rmMapViewer');
    var mapClose = guide.querySelector('[data-close-map-viewer]');
    if (mapClose) mapClose.addEventListener('click', closeMapViewer);
    if (mapViewer) mapViewer.addEventListener('click', function (event) {
      if (event.target === mapViewer) closeMapViewer();
    });
    root.document.addEventListener('keydown', function (event) {
      if (event.key === 'Escape') closeMapViewer();
    });

    root.addEventListener('hashchange', function () {
      activateGuideTab(resolveGuideTabId(root.location.hash, ids), false);
    });

    Array.prototype.slice.call(guide.querySelectorAll('[data-directory-filter]')).forEach(function (button) {
      button.addEventListener('click', function () {
        guide.setAttribute('data-directory-category', button.getAttribute('data-directory-filter'));
        Array.prototype.slice.call(guide.querySelectorAll('[data-directory-filter]')).forEach(function (item) {
          item.classList.toggle('is-active', item === button);
        });
        applyDirectoryFilters();
      });
    });
    var search = guide.querySelector('#rmDirectorySearch');
    var district = guide.querySelector('#rmDirectoryDistrict');
    if (search) search.addEventListener('input', applyDirectoryFilters);
    if (district) district.addEventListener('change', applyDirectoryFilters);

    var savedTheme = 'light';
    try { savedTheme = root.localStorage.getItem('remora-guide-theme') || 'light'; } catch (error) { /* almacenamiento opcional */ }
    setTheme(guide, savedTheme);
    var themeButton = guide.querySelector('#rmThemeToggle');
    if (themeButton) themeButton.addEventListener('click', function () {
      setTheme(guide, guide.getAttribute('data-theme') === 'dark' ? 'light' : 'dark');
    });

    prepareImages(guide);
    applyDirectoryFilters();
  }

  function loadGuide(target) {
    var url = 'https://anamnesisrol.github.io/anamnesis-assets/remora/remora-guia-contenido.html?v=directorio-20261216-2';
    return root.fetch(url, { mode: 'cors' }).then(function (response) {
      if (!response.ok) throw new Error('HTTP ' + response.status);
      return response.text();
    }).then(function (html) {
      target.innerHTML = html;
      initRemoraGuide();
    }).catch(function () {
      target.innerHTML = '<p class="rm-load-error">No se pudo cargar la guía. Recarga la página para intentarlo de nuevo.</p>';
    });
  }

  function bootstrap() {
    var existing = getGuide();
    if (existing) { initRemoraGuide(); return; }
    var target = root.document.getElementById('rm-guide-root');
    if (target) loadGuide(target);
  }

  return {
    normalizeText: normalizeText,
    resolveGuideTabId: resolveGuideTabId,
    resolveDistrictTarget: resolveDistrictTarget,
    resolveMapZoomSource: resolveMapZoomSource,
    matchesDirectoryCard: matchesDirectoryCard,
    activateGuideTab: activateGuideTab,
    openMapViewer: openMapViewer,
    closeMapViewer: closeMapViewer,
    applyDirectoryFilters: applyDirectoryFilters,
    initRemoraGuide: initRemoraGuide,
    bootstrap: bootstrap
  };
});
