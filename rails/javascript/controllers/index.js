// Register every Stimulus controller here (esbuild bundles this file; there
// is no import map, so new controllers must be added by hand). Ones only a
// page or two use go in app/javascript/bundles instead (see lazy.js).

import { application } from "./application"

import MenuController from "./menu_controller"
application.register("menu", MenuController)

import ToastController from "./toast_controller"
application.register("toast", ToastController)

import TabBarController from "./tab_bar_controller"
application.register("tab-bar", TabBarController)

import { registerLazily } from "./lazy"
registerLazily(application)
