//==========================================================
// uploadFILE
// POSTによるファイルアップロード用のモジュール
// (要: hspext.as, encode.as)
//
// str server_url      : サーバーURL
// str endpoint_name   : エンドポイント名
// str post_keyname    : サーバー側で受け取る時のキー名
// array ref_chk       : チェックボックスの状態を示す配列
// array ref_filepath  : ファイルパスの格納された配列
//==========================================================
#module "uploadFILE" server_url, endpoint_name, post_keyname, ref_chk, ref_filepath

#define MAX_FILE_AMOUNT 10          // アップロードするファイルの最大個数
#define GROUP_ID_LENGTH 12          // upload_IDの桁数
#define TITLE_NAME "Maha AI Image Generator"
#define CURL_TIMEOUT_SEC 15 	    // curlのタイムアウト時間 (秒)

#modinit str str_1, str str_2, str str_3, array array_1, array array_2
    // コンストラクタ(init処理)
    dim ref_chk, MAX_FILE_AMOUNT
    sdim ref_filepath, 3200, MAX_FILE_AMOUNT

    server_url = str_1
    endpoint_name = str_2
    post_keyname = str_3

    responce_upload_id = "" // サーバーから受け取るuploadIDを格納

    repeat MAX_FILE_AMOUNT
        // 配列変数の受け渡し
        //HACK ポインタ渡しができないか要検証
        ref_chk(cnt) = array_1(cnt)
        ref_filepath(cnt) = array_2(cnt)
    loop

    // ファイルのグループを識別するID発行
    upload_id = generate_random_str(thismod, GROUP_ID_LENGTH)

    // モジュール内の変数宣言
	sdim log_mes, 32000		// ログテキスト格納用
	mesbox_id = 0			// ログ表示メッセージボックスのID格納用
    sdim upload_file_list, 512, MAX_FILE_AMOUNT // アップロードするファイルパス格納用
    
    return

#modterm
    // デストラクタ (オブジェクト消滅時の処理)
    log_update thismod, "アップロード処理を終了しました\n"
	title TITLE_NAME
    return

/********************************************************/
/* log_update log_mes :str
/* ログを追記したうえで、メッセージボックスを更新する
/*
/* log_line		:str	追加するログのテキストライン
/********************************************************/
#modfunc local log_update str str_1
	log_line = str_1
	log_mes += log_line
	objprm mesbox_id, log_mes
	sendmsg objinfo(mesbox_id, 2), $00B6, 0, 99999 ; キャレットを最下行に移動
	return

/************************************************/
/* generate_random_str(num_char :int) -> str
/* 指定文字数でランダムな文字列を生成する
/*
/* num_char     :int    生成する文字数
/***********************************************/
#modcfunc local generate_random_str int int_1
    generate_str_len = int_1
    randomize
    random_str = ""
    repeat generate_str_len
        random_num = rnd(36)    // 数字(0-9) + アルファベット26文字
        if random_num > 9 {
            random_char = ""
            poke random_char, 0, $61 + (random_num-10)
        }else{
            random_char = str(random_num)
        }

        random_str += random_char
    loop
    return random_str

/*********************************************************************/
/* curl_upload_POST(request_URL     :str
                    key_name        :str
                    upload_id       :str
                    send_filepath   :str
                    timeout_sec     :int) -> str
/* Windows標準搭載のcurlで、POSTを使ってアップロードする
/*
/* request_url      : str	    サーバーURL (API名まで)
/* key_name:        : str       サーバー側で受け取る時のキー名
/* upload_id        : str       ファイルのグループ名 (リクエスト識別用)
/* send_filepath    : str       送信するファイルのパス
/* timeout_sec      : int       タイムアウト時間 (秒)
/* [WARN] URLに & が含まれる際は "" で囲む 
/**********************************************************************/
#modcfunc curl_upload_POST str str_1, str str_2, str str_3, int int_1
    request_url = str_1
    post_keyname = str_2
    send_filepath = str_3
    timeout_sec = int_1
    sdim result_exec, 4000
	sdim output_curl, 4000

    log_update thismod, getpath(send_filepath, 8) + "を送信中..\n"
    cmd = ""
    cmd += "curl -s -X POST -F "
    cmd += "\"" + post_keyname + "=@" + send_filepath + "\" " 
    cmd += "-F \"" + "reference_id=" + upload_id + "\" "
    cmd += " --max-time " + str(timeout_sec) + " "
    cmd += request_url

    pipeexec@ result_exec, cmd, 1   // NOTE @はグローバル空間を意味する (拡張命令の呼び出し)
    if stat: return result_exec    // 実行エラー
    
    repeat
        // pipegetで出力を得るまでループ
        pipeget@ output_curl    // 注: pipegetはプロセス終了まで回し続ける
        if stat = 0: break
        wait 10
    loop

    return result_exec

/*******************************************************/
/* check_upload_file() -> int
/* チェックリストとファイルパスを参照する
/* モジュール変数upload_file_listにファイルパスを格納する
/* 検出したファイル数を返却し、エラーで0を返す
/*******************************************************/
#modcfunc local check_upload_file
    count = 0

    foreach ref_chk
        // ref_chkの要素数だけループ
        if ref_chk(cnt) = 1{
            exist ref_filepath(cnt)
            if strsize < 0 {
                // 指定パスにファイルが存在しない場合
                log_update thismod, ref_filepath(cnt) + "が見つかりませんでした\n"
                upload_file_list(0) = ""    // 要素の最初に空文字列を代入 (エラー処理)
                return 0
            }else{
                upload_file_list(count) = ref_filepath(cnt)
                count++
            }
        }
    loop

    return count

/**********************************************************/
/* read_json_str(json_data :str,
/*				 search_word :str) -> str
/* JSONデータを読み取って、指定要素で検索した結果を返す
/* 検索に失敗した場合は文字列を空にして返す
/*
/* json_data :str		検索対象のJSONデータ
/* search_word :str		検索する要素名
/**********************************************************/
#modcfunc local read_json_str str str_1, str str_2
	json_data = str_1
	search_word = str_2

	json_data = utf8n2sjis@(json_data)	// SJISに変換
	jsonopen@ json_pnt, json_data	// json_pntにJSONポインタ値を格納
	jsongets@ result_str, search_word
	if stat = 1{
		jsonclose@
		return ""
	}
	jsonclose@
    nkfcnv@ result_str, result_str, "-c"	// 改行コードをWindows仕様(CRLF)に
	return result_str


/********************************************************/
/* get_upload_id()
/*
/* 変数responce_upload_idを返す
/* (HSPは外部からメンバ変数にアクセスできない)
/********************************************************/
#modcfunc get_upload_id
    return responce_upload_id

/*********************************************************/
/* post_request_upload(mesbox_id :int, mesbox_text :str) -> array
/* *up_fileのセットアップ関数
/* サーバーから受信したJSONの格納された文字列をまとめて返す
/* エラーで空文字列を返す
/*
/* mesbox_id	:int	メッセージボックスのオブジェクトID
/* mesbox_text  :str    メッセージボックスの文字列変数
/*********************************************************/
#modcfunc post_request_upload int int_1, str str_1
    mesbox_id = int_1
    log_mes = str_1
    sdim upload_file_array, 1024, MAX_FILE_AMOUNT // アップロードファイルのパス群を格納
    sdim result_json, 32000   // サーバーから受信したJSONを格納

    log_update thismod, "ファイルのアップロード処理を開始します..\n"

    post_request_num = check_upload_file(thismod)
    if post_request_num = 0{
        log_update thismod, "POST: アップロードファイルが存在しません\n"
        return 0
    }
    log_update thismod, str(post_request_num) + "個のファイルを検出..\n"

    // 検出したファイルの個数だけPOSTする
    foreach upload_file_list
        if upload_file_list(cnt) = "": break 
        result_json = curl_upload_POST(thismod, server_url + endpoint_name, post_keyname, upload_file_list(cnt), CURL_TIMEOUT_SEC) + "\n"
        if result_json = "" {
            log_update thismod, "curlの実行中にエラーが発生しました\n"
		    return 0
        }
        
        // 返却されたJSONを確認
        result_json_status = ""
        result_json_status = read_json_str(thismod, result_json, "status")
        if result_json_status != "completed"{
            // ステータスにcompleted以外が含まれている		
			log_update thismod, "POST: 異常なレスポンスを検出\n"
            if read_json_str(thismod, result_json, "status") = ""{
                // statusが空 (レスポンスなし)
                log_update thismod, "サーバーから応答がありません\n"
                return 0
            }
			log_update thismod, "status: " + read_json_str(thismod, result_json, "status") + "\n"
			log_update thismod, "message: " + read_json_str(thismod, result_json, "message") + "\n"
			return 0
        }
    loop

    // 最後に受け取ったJSONでupload_idを確認する
    responce_upload_id = read_json_str(thismod, result_json, "upload_id")
    if upload_id != responce_upload_id{
        log_update thismod, "サーバー側のupload_idが一致していません\n"
        return 0
    }

	return 1

#global