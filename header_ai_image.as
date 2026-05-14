#define DEBUG_MODE_SWITCH 0

#define TITLE_NAME "Maha AI Image Generator"
#define SCREEN_X 560
#define SCREEN_Y 520
#define SCREEN_EXPANSION 400
#define SCREEN_COLOR_RED 255
#define SCREEN_COLOR_GREEN 255
#define SCREEN_COLOR_BLUE 255

#define PREVIEW_POS_X 570
#define PREVIEW_POS_Y 360
#define PREVIEW_SIZE_X 375
#define PREVIEW_SIZE_Y 150

#define SERVER_URL_AND_PORT "http://10.0.0.11:15377/"

#define POST_ENDPOINT_NAME "upload"
#define POST_KEY_NAME "reference_file_upload"
#define MAX_UPFILE_AMOUNT 10

#include "hspext.as"
#include "hspinet.as"
#include "encode.as"
#include "DragAndDropModule.hsp"

#include "mod_requestAPI.as"
#include "mod_uploadFILE.as"
#include "mod_ImageFileDraw.as"
#include "gui_ai_image_ui.as"

#include "ai_image_ui.hsp"