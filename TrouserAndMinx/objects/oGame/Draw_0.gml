// The sky is drawn in GUI-sized pictures, so shift the drawing to where the camera is.
matrix_set(matrix_world, matrix_build(view_x, view_y, 0, 0, 0, 0, 1, 1, 1));
tm_backdrop(level.theme, cam_x);
matrix_set(matrix_world, matrix_build_identity());
