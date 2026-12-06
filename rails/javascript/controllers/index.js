// Register every Stimulus controller here (esbuild bundles this file; there
// is no import map, so new controllers must be added by hand).

import { application } from "./application"

import ColorPickerController from "./color_picker_controller"
application.register("color-picker", ColorPickerController)

import ClipboardController from "./clipboard_controller"
application.register("clipboard", ClipboardController)

import MenuController from "./menu_controller"
application.register("menu", MenuController)

import ToastController from "./toast_controller"
application.register("toast", ToastController)

import PhotoUploadController from "./photo_upload_controller"
application.register("photo-upload", PhotoUploadController)

import { registerHearthAuth } from "hearth_auth" // passkey controllers, from the Hearth Auth gem
registerHearthAuth(application)

import TabBarController from "./tab_bar_controller"
application.register("tab-bar", TabBarController)

