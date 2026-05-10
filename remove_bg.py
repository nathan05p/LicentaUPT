from PIL import Image

def remove_background(input_path, output_path, dark_threshold=50, gray_threshold=120):
    """
    Remove dark AND medium-gray backgrounds.
    dark_threshold: pure black pixels
    gray_threshold: for habits icon which has a blue-gray shadow bg
    """
    img = Image.open(input_path).convert("RGBA")
    width, height = img.size
    
    pixels = img.getdata()
    new_pixels = []
    
    for r, g, b, a in pixels:
        # Near-black pixels -> transparent
        if r < dark_threshold and g < dark_threshold and b < dark_threshold:
            new_pixels.append((r, g, b, 0))
        # Blue-gray shadow (like habits icon background)
        # Detect grayish pixels where R≈G≈B and all below gray_threshold
        elif (abs(r - g) < 25 and abs(g - b) < 25 and abs(r - b) < 25 
              and r < gray_threshold and g < gray_threshold and b < gray_threshold):
            new_pixels.append((r, g, b, 0))
        # Pixel is actual content
        else:
            new_pixels.append((r, g, b, a))
    
    new_img = Image.new("RGBA", img.size)
    new_img.putdata(new_pixels)
    
    bbox = new_img.getbbox()
    if bbox:
        new_img = new_img.crop(bbox)
    
    new_img.save(output_path, "PNG")
    print(f"OK: {output_path} -> {new_img.size}")

base = r"f:\Planning App Medieval\assets\images\icons"

# habits has a blue-gray shadow background -> higher gray threshold
remove_background(
    f"{base}\\icon_habits.png",
    f"{base}\\icon_habits.png",
    dark_threshold=60,
    gray_threshold=130  # removes the dark shadow below the leaf
)

print("Done!")
