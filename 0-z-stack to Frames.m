clc
clear
fname = 'C:\\Image.tif';
info = imfinfo(fname);
num_images = numel(info);

% Create a directory to save the frames
output_dir = 'C:\\Image.tif';
if ~isfolder(output_dir)
    mkdir(output_dir);
end

% Loop through each image in the z-stack
for jj = 1:num_images
    % Read the image
    img = imread(fname, jj, 'Info', info);
    
    % Construct the filename for the current frame
    frame_name = sprintf('Frame_%d.tif', jj);
    full_path = fullfile(output_dir, frame_name);
    
    % Save the current frame as a separate TIFF file
    imwrite(img, full_path);
end
