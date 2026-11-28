"""__TITLE__ - pygame starter: move the square with arrow keys."""
import pygame

WIDTH, HEIGHT, FPS, SPEED = 640, 360, 60, 240


def main() -> None:
    pygame.init()
    screen = pygame.display.set_mode((WIDTH, HEIGHT))
    pygame.display.set_caption("__TITLE__")
    clock = pygame.time.Clock()
    player = pygame.Rect(WIDTH // 2, HEIGHT // 2, 32, 32)

    running = True
    while running:
        dt = clock.tick(FPS) / 1000
        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False

        keys = pygame.key.get_pressed()
        player.x += int((keys[pygame.K_RIGHT] - keys[pygame.K_LEFT]) * SPEED * dt)
        player.y += int((keys[pygame.K_DOWN] - keys[pygame.K_UP]) * SPEED * dt)
        player.clamp_ip(screen.get_rect())

        screen.fill((20, 24, 32))
        pygame.draw.rect(screen, (80, 200, 120), player)
        pygame.display.flip()

    pygame.quit()


if __name__ == "__main__":
    main()
