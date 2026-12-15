import { setupSentry } from './helpers/sentry';
setupSentry();

import { Turbo } from '@hotwired/turbo-rails';
Turbo.start();

import 'bootstrap';

import WebFont from 'webfontloader';

import './occupancy/counter';
import { setupFormValidation } from './forms/validation';

setupFormValidation();

WebFont.load({
  google: {
    families: ['Roboto:300,400,500']
  }
});

document.addEventListener('turbo:load', () => {});
