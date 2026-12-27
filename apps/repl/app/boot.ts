/**
 * index.html loads this file after it paints the app shell.
 *
 * app.css comes first, because the styles of the components override it.
 * That does not work from app.ts: Vite puts the imports of its globs before all others.
 */
import './styles/app.css';

import Application from './app.ts';
import environment from './config/environment.ts';

Application.create(environment.APP);
