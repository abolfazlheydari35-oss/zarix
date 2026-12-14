import { render } from 'preact';
import { App as CapApp } from '@capacitor/app';
import { Capacitor } from '@capacitor/core';
import 'vazirmatn/Vazirmatn-Variable-font-face.css';
import './ui/styles.css';
import { App } from './ui/app';
import { store } from './ui/store';

render(<App />, document.getElementById('app')!);
store.start();

if (Capacitor.isNativePlatform()) {
  CapApp.addListener('backButton', () => {
    if (store.state.tab !== 'home') store.set({ tab: 'home' });
    else CapApp.exitApp();
  });
}
