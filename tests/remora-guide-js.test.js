'use strict';

const assert = require('node:assert/strict');
const guide = require('../remora/remora-guia-cargador.js');

assert.equal(guide.normalizeText('Rêverie, Rémora'), 'reverie, remora', 'normaliza mayúsculas y acentos');
assert.equal(guide.resolveGuideTabId('#territorio', ['descubre', 'territorio']), 'territorio', 'acepta un hash válido');
assert.equal(guide.resolveGuideTabId('#desconocido', ['descubre', 'territorio']), 'descubre', 'un hash desconocido vuelve a descubre');
assert.equal(guide.resolveGuideTabId('', ['descubre', 'territorio']), 'descubre', 'sin hash abre descubre');

assert.equal(typeof guide.resolveDistrictTarget, 'function', 'expone el resolutor de destinos de distrito');
assert.equal(
  guide.resolveDistrictTarget('distrito-costero', ['distrito-centro', 'distrito-costero']),
  'distrito-costero',
  'acepta un destino de distrito conocido'
);
assert.equal(
  guide.resolveDistrictTarget('distrito-desconocido', ['distrito-centro', 'distrito-costero']),
  '',
  'rechaza un destino de distrito inexistente'
);

assert.equal(typeof guide.resolveMapZoomSource, 'function', 'expone el resolutor del visor de mapas');
assert.equal(
  guide.resolveMapZoomSource('https://example.com/mapa-grande.jpg', 'https://example.com/mapa-mini.jpg'),
  'https://example.com/mapa-grande.jpg',
  'el visor prefiere el enlace a la imagen grande'
);
assert.equal(
  guide.resolveMapZoomSource('', 'https://example.com/mapa-mini.jpg'),
  'https://example.com/mapa-mini.jpg',
  'el visor usa la imagen visible como respaldo'
);
assert.equal(guide.resolveMapZoomSource('', ''), '', 'sin fuente no intenta abrir el visor');

const card = {
  category: 'gastronomia',
  district: 'centro',
  text: 'Tándem Thomas Huxley cocina experimental'
};
assert.equal(guide.matchesDirectoryCard(card, 'tandem', 'todos', 'todos'), true, 'la búsqueda ignora acentos');
assert.equal(guide.matchesDirectoryCard(card, '', 'gastronomia', 'centro'), true, 'combina categoría y distrito');
assert.equal(guide.matchesDirectoryCard(card, '', 'ocio', 'centro'), false, 'rechaza una categoría distinta');
assert.equal(guide.matchesDirectoryCard(card, 'thomas', 'gastronomia', 'portuario'), false, 'rechaza un distrito distinto aunque coincida el texto');

const bluebellCard = {
  category: 'gastronomia',
  district: 'centro',
  text: 'The Bluebell Louise H. Marlowe Jerry Beaumont restaurante familiar'
};
assert.equal(guide.matchesDirectoryCard(bluebellCard, 'louise', 'todos', 'todos'), true, 'encuentra al propietario desde los metadatos indexados');
assert.equal(guide.matchesDirectoryCard(bluebellCard, 'jerry', 'todos', 'todos'), true, 'encuentra al personal desde los metadatos indexados');

console.log('PASS: comportamiento puro de la guía de Rémora.');
