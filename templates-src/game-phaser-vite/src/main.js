import Phaser from "phaser";

class MainScene extends Phaser.Scene {
  create() {
    this.add.text(16, 16, "__TITLE__", { fontSize: "24px", color: "#ffffff" });
    this.player = this.add.rectangle(400, 300, 40, 40, 0x50c878);
    this.cursors = this.input.keyboard.createCursorKeys();
  }

  update(_time, delta) {
    const speed = 0.3 * delta;
    if (this.cursors.left.isDown) this.player.x -= speed;
    if (this.cursors.right.isDown) this.player.x += speed;
    if (this.cursors.up.isDown) this.player.y -= speed;
    if (this.cursors.down.isDown) this.player.y += speed;
  }
}

new Phaser.Game({
  type: Phaser.AUTO,
  width: 800,
  height: 600,
  parent: "game",
  scene: MainScene,
});
