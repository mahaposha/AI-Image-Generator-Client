goto *gui_setup_end // 関数定義の素通り

#deffunc gui_setup
    sdim server_mes, 32000
    sdim prompt_input, 32000

    sdim ref_filepath, 3200, MAX_UPFILE_AMOUNT  // 参照画像のフルパス
    sdim ref_filename, 320, MAX_UPFILE_AMOUNT   // 参照画像の名前のみ
    dim ref_chk, MAX_UPFILE_AMOUNT
    dim ref_chk_id, MAX_UPFILE_AMOUNT
    dim ref_mesbox_id, MAX_UPFILE_AMOUNT
    dim ref_button_id, MAX_UPFILE_AMOUNT
    dim preview_button_id, MAX_UPFILE_AMOUNT

    //---------------
    // GUI描画
    //---------------
    title TITLE_NAME
    screen 0, SCREEN_X + SCREEN_EXPANSION, SCREEN_Y
    width SCREEN_X, SCREEN_Y

    prompt = ""
    ai_model_name = "GPT\nGemini"
    aspect_name = "16:9\n1:1"
    mode_name = "ノーマル\nテロップ\n見出し\nスライド"
    quality_name = "High\nMedium\nLow\nAuto"
    make_amount_name = "1\n2\n3\n4\n5\n6\n7\n8"

    quality_num = 2

    // AIモデル 指定リストボックス
    pos 10+80*0, 20
    listbox ai_model_num, 20, ai_model_name

    // アスペクト比 指定リストボックス
    pos 10+80*1, 20
    listbox aspect_num, 20, aspect_name

    // モード 指定リストボックス
    pos 10+80*2, 20
    listbox mode_num, 40, mode_name

    // 品質 指定リストボックス
    pos 10+80*3, 20
    objsize 70, 40
    listbox quality_num, 20, quality_name
    objsize

    // 出力ディレクトリ指定
    pos 10+80*4, 20
    font "", 13
    mes "出力ディレクトリ名"
    pos 10+80*5+30, 18
    output_dir = ""
    input output_dir, 95, 20, 32

    // 画像生成数指定
    pos 10+80*4, 50
    font "", 13
    mes "画像生成数"
    pos 10+80*5+30, 48
    output_dir = ""
    combox make_amount_num, 10, make_amount_name

    // 背景透過 チェックボックス
    pos 10+80*4, 80
    transparent_chk = 0	// チェックOFF
    chkbox "背景透過", transparent_chk

    // ファイル参照モード チェックボックス
    pos 10+80*5, 80
    ref_mode = 0	// チェックOFF
    objsize 100,24
    chkbox "画像送信モード", ref_mode

    // 参照ファイルorディレクトリ指定
    repeat MAX_UPFILE_AMOUNT
        // 番号
        pos 570, 35*cnt+19
        mes strf("%02d", cnt+1)

        // チェックボタン
        pos 590, 35*cnt+18
        objsize 15,15
        chkbox "", ref_chk(cnt)
        ref_chk_id(cnt) = stat

        // パス表示mesbox
        pos 610, 35*cnt+16
        mesbox ref_filename(cnt), 160, 20, 0
        ref_mesbox_id(cnt) = stat

        // ファイル選択ボタン
        pos 780, 35*cnt+15
        objsize
        button gosub "ファイル選択", *select_file
        ref_button_id(cnt) = stat

        // プレビューボタン
        pos 850, 35*cnt+15
        objsize
        button gosub "プレビュー", *preview_mode
        preview_button_id(cnt) = stat

    loop

    // プロンプト入力ボックス
    pos 10, 110
    mesbox prompt_input, 530, 300, 1

    // サーバーメッセージ
    pos 10, 420
    mesbox server_mes, 440, 80, 0
    log_mesbox_id = stat

    // 送信ボタン
    pos 470, 420
    button goto "送信", *send_data
    send_button_id = stat

    // 最前面表示 チェックボックス
    pos 473, 460
    always_ontop = 0	// チェックOFF
    chkbox "最前面", always_ontop

    objsel log_mesbox_id
    return

/*************************************************/
/* append_filepath_list(filepath :str) -> int
/* アップロードファイルのリストの空欄にパスを追加
/* 成功で1, 失敗で0を返す
/*
/* filepath_new     : str   追加するファイルのパス
/*************************************************/
#defcfunc append_filepath_list str str_1
    filepath_new = str_1

    // チェックされていないリスト番号を探す
    search_bool = 0
    for i, 0, MAX_UPFILE_AMOUNT, 1
        if ref_chk(i) = 0 {
            search_bool = 1 // 検索成功
            _break
    }
    next

    if search_bool = 0{
        // リストに空きがない
        dialog "アップロードリストに空きがありません"
        return 0
    }

    repeat MAX_UPFILE_AMOUNT
        if ref_filepath(cnt) = filepath_new {
            // 同一ファイルが存在する
            dialog "同一のファイルが既に格納されています\n" + filepath_new
            return 0
        }
    loop

    if search_bool = 1 {
        // 非チェックが見つかっていればパスを格納
        ref_filepath(i) = filepath_new
        ref_filename(i) = getpath(ref_filepath(i), 8)	// パスからファイル名を抽出
        objprm ref_mesbox_id(i), ref_filename(i)
        ref_chk(i) = 1	// チェックボックスをON
        objprm ref_chk_id(i), ref_chk(i)
        return 1
    }else{
        // リストに空きがない
        dialog "アップロードリストに空きがありません"
        return 0
    }


*gui_setup_end