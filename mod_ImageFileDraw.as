//================================================
// ImageFileDraw
// 画像ファイル表示用のモジュール
//
// int window_id    : 描画先ウィンドウID
// int boxf_red     : 短形塗りつぶしRED   (0-255)
// int boxf_green   : 短形塗りつぶしGREEN (0-255)
// int boxf_blue    : 短形塗りつぶしBLUE  (0-255)
//================================================
#module "ImageFileDraw" window_id, boxf_red, boxf_green, boxf_blue

#modinit int int_1, int int_2, int int_3, int int_4
    // コンストラクタ(init処理)
    window_id = int_1
    boxf_red = int_2
    boxf_green = int_3
    boxf_blue = int_4
    return

/***************************************************/
/* scalable_image_draw(image_filepath :str, 
/*                     draw_pos_x  :int,
/*                     draw_pos_y  :int,
/*                     draw_size_x :int,
/*                     draw_size_y :int) -> int
/* 画像ファイルのサイズを指定範囲内に伸縮して表示する
/* 成功で1, 失敗で0を返す
/*
/* image_filepath :str  画像のパス
/* draw_pos_x :int      描画するX座標
/* draw_pos_y :int      描画するY座標
/* draw_size_x :int     描画するエリアの横幅
/* draw_size_y :int     描画するエリアの縦幅
/****************************************************/
#modcfunc scalable_image_draw str str_1, int int_1, int int_2, int int_3, int int_4
    image_filepath = str_1
    draw_pos_x = int_1
    draw_pos_y = int_2
    draw_size_x = int_3
    draw_size_y = int_4

    // ファイルの存在を確認
    exist image_filepath
    if strsize = -1{
        // 指定パスにファイルが存在しない
        return 0
    }

    celload image_filepath
    celload_id = stat   // 画像の読み込み先ウィンドウID

    gsel celload_id, 0	// 作業ウィンドウ変更
	image_size_x = ginfo_sx
	image_size_y = ginfo_sy

    draw_ratio = 1.0
    if image_size_x > draw_size_x {
        // 画像の横幅がプレビュー範囲より大きい
        draw_ratio = double(draw_size_x) / image_size_x
    }
    image_size_y = image_size_y * draw_ratio
    if image_size_y > draw_size_y {
        // 画像の縦幅が、縮小計算後もプレビュー範囲より大きい
        draw_ratio = double(draw_size_y) / image_size_y
    }

    // プレビュー範囲の短形塗りつぶし
    gsel window_id, 0	// 作業ウィンドウを戻す
    color boxf_red, boxf_green, boxf_blue
    boxf draw_pos_x, draw_pos_y, draw_pos_x + draw_size_x, draw_pos_y + draw_size_y
    color

    // 画像を伸縮して表示
    pos draw_pos_x, draw_pos_y
	celput celload_id, 0, draw_ratio, draw_ratio

    return 1
    
#global