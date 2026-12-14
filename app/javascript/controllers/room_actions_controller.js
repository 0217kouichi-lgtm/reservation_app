
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "menu"]

  // 三点ボタンをクリックしたとき
  toggle(event) {
    const clickedButton = event.currentTarget

    // クリックされた施設の操作領域を取得
    const actionItem = clickedButton.closest("[data-room-actions-item]")

    const clickedMenu = actionItem.querySelector(
      '[data-room-actions-target="menu"]'
    )

    // クリック前にメニューが閉じていたか確認
    const shouldOpen = clickedMenu.hidden

    // すべてのメニューを閉じる
    this.menuTargets.forEach((menu) => {
      menu.hidden = true
    })

    // すべての三点ボタンを閉じた状態にする
    this.buttonTargets.forEach((button) => {
      button.setAttribute("aria-expanded", "false")
    })

    // クリックされたメニューだけを開く
    if (shouldOpen) {
      clickedMenu.hidden = false
      clickedButton.setAttribute("aria-expanded", "true")
    }
  }

  // 削除操作に進む前にメニューを閉じる
  close(event) {
    const actionItem = event.currentTarget.closest("[data-room-actions-item]")

    const menu = actionItem.querySelector(
      '[data-room-actions-target="menu"]'
    )

    const button = actionItem.querySelector(
      '[data-room-actions-target="button"]'
    )

    menu.hidden = true
    button.setAttribute("aria-expanded", "false")
  }

  // メニューの外側をクリックしたとき
  closeOnOutsideClick(event) {
    // 三点ボタンやメニュー内部のクリックなら何もしない
    if (
      event.target.closest('[data-room-actions-target="button"]') ||
      event.target.closest('[data-room-actions-target="menu"]')
    ) {
      return
    }

    // それ以外の場所をクリックしたら全メニューを閉じる
    this.menuTargets.forEach((menu) => {
      menu.hidden = true
    })

    this.buttonTargets.forEach((button) => {
      button.setAttribute("aria-expanded", "false")
    })
  }
}
