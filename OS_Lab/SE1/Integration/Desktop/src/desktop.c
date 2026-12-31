typedef unsigned char u8;
typedef unsigned short u16;

//#define VGA_MEMORY ((u8*)0xA0000)
#define VGA_MEMORY ((u8 __far *)0xA0000000L)
#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 200

void clear_screen(u8 color)
{
    u16 i;

    for (i = 0; i < SCREEN_WIDTH * SCREEN_HEIGHT; i++)
        VGA_MEMORY[i] = color;
}

void put_pixel(u16 x, u16 y, u8 color)
{
    if (x >= SCREEN_WIDTH || y >= SCREEN_HEIGHT)
        return;

    VGA_MEMORY[y * SCREEN_WIDTH + x] = color;
}

void draw_icon(void)
{
    u16 x, y;
    int dx, dy;

    for (y = 10; y < 42; y++)
    {
        for (x = 10; x < 42; x++)
        {
            dx = (int)x - 26;
            dy = (int)y - 26;

            if (dx * dx + dy * dy <= 180)
                put_pixel(x, y, 7);
        }
    }

    for (y = 20; y < 32; y++)
    {
        for (x = 20; x < 32; x++)
        {
            dx = (int)x - 26;
            dy = (int)y - 26;

            if (dx * dx + dy * dy <= 25)
                put_pixel(x, y, 0);
        }
    }
}

void desktop_main(void)
{
    clear_screen(0);
    draw_icon();

    while (1)
    {
    }
}
