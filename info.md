Resize dimensions
You can set the target dimensions of your resized image by specifying width, height, and/or the target aspect ratio as qualifiers of your resize transformation.

To set dimensions using exact pixel values:

Use an integer value for w (width) or h (height). For example, w_150 sets the width to exactly 150 pixels.
To set dimensions relative to the original:

Use a decimal value for width or height. For example, w_0.5 sets the width to half the original width.
Use ih or iw as values to set the dimension to the initial height or initial width of the original image respectively. For example, w_iw sets the width to the same value as the original width. This may be useful when applying chained transformations or setting the dimensions of an overlay.
To set dimensions using aspect ratio:

Use the ar (aspect ratio) parameter with one of the following formats:

a:b where a signifies the relative width and b the relative height (e.g., ar_4:3 or ar_16:9).
A decimal value representing the ratio of the width divided by the height (e.g., ar_1.33 or ar_2.5). 1.0 is a perfect square.
Automatic dimension calculation:

In most cases, you'll specify both width and height or width/height along with an aspect ratio to define the exact required dimensions. However, in rare cases, you may choose to specify only one of these three resize qualifiers, and let Cloudinary automatically determine the missing dimension as follows:

If you provide only width or only height, then the other dimension is automatically calculated to deliver the original aspect ratio. For example, if your original asset is 400*600, then specifying c_crop,w_200 is the same as specifying c_crop,w_200,h_300. Supported for all resize and crop modes.
If you provide only the aspect ratio (for cropping modes only):

If ar > 1, the original width is maintained and the height is cropped to deliver the requested ratio.
If ar < 1, the original height is maintained, and the width is cropped accordingly.
If ar == 1:
If the image is wider than taller, the result will use the full height of the image and crop the width as needed.
If the image is taller than wider, the result will use the full width of the image and crop the height as needed.
Providing only the aspect ratio is not supported for imagga_crop.
Note If you want to resize only one dimension, and keep the other dimension at its original size (rather than the automatic determination described above), you can specify only width or only height, and add the fl_ignore_aspect_ratio flag qualifier.
Resize and crop modes
When changing the dimensions of an uploaded image by setting the image's height, width, and/or aspect ratio, you need to decide how to resize or crop the image to fit into the requested size. Use the c (crop/resize) parameter for selecting the crop/resize mode. Cloudinary supports the following image resize/crop modes:

Crop/resize mode	Behavior
Cropping modes	If the requested dimensions have a different aspect ratio than the original, these modes crop out part of the image.
fill	Resizes the image to fill the specified dimensions without distortion. The image may be cropped as a result.
lfill	Same as fill, but only scales down the image.
fill_pad	Same as fill, but avoids excessive cropping by adding padding when needed. Supported only with automatic cropping.
crop	Extracts a region of the specified dimensions from the original image without first resizing it.
thumb	Creates a thumbnail of the image with the specified dimensions, based on a specified gravity. Scaling may occur.
auto	Automatically determines the best crop based on a specified gravity. Scaling may occur.
Resize modes	These modes adjust the size of the delivered image without cropping out any elements of the original image.
scale	Resizes the image to the specified dimensions without necessarily retaining the original aspect ratio.
fit	Resizes the image to fit inside the bounding box specified by the dimensions, maintaining the aspect ratio.
limit	Same as fit, but only scales down the image.
mfit	Same as fit, but only scales up the image.
pad	Resizes the image to fit inside the bounding box specified by the dimensions, maintaining the aspect ratio, and applies padding if the resized image does not fill the whole area.
lpad	Same as pad, but only scales down the image.
mpad	Applies padding to fill the whole area specified by the dimensions if the original image is smaller than those dimension.
Add-on resize and crop modes	These modes adjust the size and/or crop the image using an add-on.
imagga_scale	Performs smart scaling, using the Imagga Crop and Scale add-on.
imagga_crop	Performs smart cropping, using the Imagga Crop and Scale add-on.
Note When creating dynamic delivery URLs, if you specify only the width and/or height parameters, but no cropping mode (no c_<mode>), the image is scaled to the new dimensions by default. However, there is no default cropping mode when using the Cloudinary SDK helper methods (see Embedding images in web pages using SDKs), so a cropping mode must be explicitly set.
Some of the cropping modes keep only a certain part of the original image in the resulting image. By default, the center of the image is kept in the crop, but this is not always ideal. To keep the parts of the image that are important to you, you can use the gravity parameter. For example, you can specify to keep faces, text, or certain objects in the crop, or gravitate towards an automatically determined area of interest. You can also guide the crop towards areas of your image defined by compass points, for example, north to keep the top part of the image, or south_east to keep the bottom-right part. Additionally, if you know the coordinates of the area you want to keep, you can explicitly specify these.
ejemplo
https://res.cloudinary.com/demo/image/upload/c_fill,h_200,w_200/docs/camera-640.jpg
https://res.cloudinary.com/demo/image/upload/c_fill,h_250,w_250/docs/camera.jpg

Automatic image quality – fine tuning
q_auto:best – The least aggressive algorithm, which compresses the files as much as possible without compromising the visual quality at all.
q_auto:good – Delivers a relatively small file size with good visual quality. The image might include a few minor visual artifacts that are only apparent on very close visual inspection of the image. This setting is the optimal balance between file size and visual quality.
q_auto:eco – A more aggressive algorithm, which prioritizes smaller files at the cost of a slightly lower visual quality that is only apparent on close visual inspection.
q_auto:low – The most aggressive algorithm, which results in the smallest files, allowing for lower visual quality.
https://res.cloudinary.com/demo/image/upload/w_600/q_auto:low/beach_huts.jpg
https://res.cloudinary.com/demo/image/upload/w_600/q_auto:good/beach_huts.jpg
https://res.cloudinary.com/demo/image/upload/w_600/q_80/beach_huts.jpg
https://res.cloudinary.com/demo/image/upload/w_600/q_100/beach_huts.jpg


Transformation URL structure
The default Cloudinary asset delivery URL has the following structure:
https://res.cloudinary.com/<cloud_name>/<asset_type>/<delivery_type>/<transformations>/<version>/<public_id>.<extension>