//=====================================================
//	requestAPI
//	APIリクエスト用のモジュール (要: hspext.as, hspinet.as encode.as)
//
//  str server_url			: サーバーURL
//	str prompt_input		: 入力プロンプト
//	int ai_model_num 		: AIモデルの選択番号
//	int aspect_num			: アスペクト比の選択番号
//	int mode_num			: 生成モードの選択番号
//	int quality_num 		: 品質の選択番号
//	int make_amount_num 	: 生成枚数の選択番号
//	int reference_chk		: 画像参照モードの真偽
//	int transparent_chk 	: 背景透過処理の真偽
//	str upfile_group_id		: POSTの処理で受け取ったID
//	str output_dir			: 出力先ディレクトリの名前
//=====================================================
#module "requestAPI" server_url, prompt_input, ai_model_num, aspect_num, mode_num, quality_num, make_amount_num, reference_chk, upfile_group_id, transparent_chk, output_dir

#define AI_MODEL_AMOUNT 2					// AIのモデルの数
#define AI_MODEL_NAME_LIST "gpt","gemini"	// モデル名
#define TITLE_NAME "Maha AI Image Generator"
#define GET_ENDPOINT_NAME "request"			// GETリクエストのエンドポイント
#define STATUS_ENDPOINT_NAME "status"		// ジョブステータス確認のエンドポイント
#define WAIT_TIME_STATUS_CHECK 5000			// ステータス確認の待機時間
#define CURL_TIMEOUT_SEC 10					// curlのタイムアウト時間 (秒)

#modinit str str_1, str str_2, int int_1, int int_2, int int_3, int int_4, int int_5, int int_6, int int_7, str str_3, str str_4
	// コンストラクタ(init処理)
	sdim prompt_input, 32000
	server_url = str_1
	prompt_input = str_2
	ai_model_num = int_1
	aspect_num = int_2
	mode_num = int_3
	quality_num = int_4
	make_amount_num = int_5
	reference_chk = int_6
	upfile_group_id = str_3
	transparent_chk = int_7
	output_dir = str_4

	// モジュール内の変数宣言
	sdim log_mes, 32000		// ログテキスト格納用
	sdim prompt, 32000		// プロンプト処理用
	mesbox_id = 0			// ログ表示メッセージボックスのID格納用
	job_id = ""				// ジョブID
	job_status = ""			// ジョブのステータス
	job_mes = ""			// ジョブの保有するメッセージ

	// AIモデルの名前を定義
	sdim request_api_name, 512, AI_MODEL_AMOUNT
	request_api_name = AI_MODEL_NAME_LIST

	return

#modterm
	// デストラクタ (オブジェクト消滅時の処理)
	log_update thismod, "接続処理を終了しました\n"
	title TITLE_NAME
	return

/*********************************************************/
/* curl_request_GET(request_URL :str
/*					timeout_sec	:int) -> str
/* Windows標準搭載のcurlで、GETリクエストを要求する
/* curlで得られたレスポンスを返す
/*
/* request_url : str	curlでリクエストするURL全文
/* timeout_sec : int	タイムアウト時間 (秒)
/*********************************************************/
#modcfunc curl_request_GET str str_1, int int_1
	request_url = str_1
	timeout_sec = int_1
	sdim result_exec, 4000
	sdim output_curl, 4000

	cmd = ""
	cmd += "curl -s "
	cmd += "--max-time " + str(timeout_sec) + " "
	cmd += request_url

	pipeexec@ result_exec, cmd, 1	// NOTE @はグローバル空間を意味 (拡張命令の呼び出し)
	if stat: return result_exec    // 実行エラー
	repeat
		// pipegetで出力を得るまでループ
		pipeget@ output_curl	// 注: pipegetはプロセス終了まで回し続ける
		if stat = 0: break
		wait 10
	loop

	return result_exec

/************************************************/
/* linebreak_encode(raw_text :str) -> str
/* 文字列の改行を%0Aに変換する。URLエンコード用。
/* 要: hspinet.as
/*
/* raw_text :str	改行を変換する文字列
/************************************************/
#modcfunc local linebreak_encode str str_1
    raw_text = ""
    raw_text = str_1
	result = ""	// 結果を格納する文字列変数
	if raw_text = "": return result
	
	notesel raw_text
	repeat notemax-1
		noteget text_line, cnt
		nkfcnv@ text_line, text_line, "-w"
		urlencode@ text_line, text_line
		result += text_line
		result += "%0A"
	loop
	noteget text_line, notemax-1
	nkfcnv@ text_line, text_line, "-w"
	urlencode@ text_line, text_line
	result += text_line	// 末尾は改行しない

	return result

/**********************************************************/
/* job_status_check(json_data :str) -> int
/* JSONデータを読み取り、ステータス情報を整理する
/* ジョブ動作中は2、 ジョブメッセージが更新された場合は1を返す
/* エラーまたはジョブ完了で0を返す
/* job_mesにジョブメッセージを格納
/*
/* json_data :str	サーバーから受信したJSONデータ
/**********************************************************/
#modcfunc local job_status_check str str_1
	json_data = str_1
	json_data = utf8n2sjis@(json_data)	// SJISに変換
	jsonopen@ json_pnt, json_data	// json_pntにJSONポインタ値を格納
	jsongets@ job_status, "status", json_pnt
	jsongets@ job_mes, "message", json_pnt
	//jsongets@ job_id, "job_id", json_pnt
	jsonclose@
	nkfcnv@ job_mes, job_mes, "-c"

	switch job_status
		case "error"
			// エラーが返却されたとき
			log_update thismod, "GET: サーバーからエラーを受信..\n"
			log_update thismod, job_mes
			return 0
			swbreak
		case "running"
			// メッセージ内容が変更されていれば更新
			if job_mes != pre_job_mes{
				log_update thismod, job_mes
			    pre_job_mes = job_mes
                return 1
			}
		    return 1
			swbreak
		case "completed"
			// 画像生成が完了
			log_update thismod, "GET: 画像生成が完了しました\n"
			return 0
			swbreak
		default
			// 未定義のステータス
			log_update thismod, "GET: 未定義のメッセージを受信..\n"
			log_update thismod, "status:" + job_status + "\n"
			log_update thismod, "message:" + job_mes
			return 0
			swbreak
	swend

/*********************************************************/
/* join_request_param(request_name :str, prompt_text :str) -> str
/* 各種パラメータを結合して、リクエスト用のURLを生成する。
/*
/* request_name :str	リクエストするAPI名
/* prompt_text :str		プロンプト本文
/*********************************************************/
#modcfunc local join_request_param str str_1, str str_2
	// リストの番号は1からにする（0はサーバー側でエラー扱いになるので）
	req_path = ""
	req_path += str_1 + "?"
	req_path += "ai_model_name=" + request_api_name(ai_model_num)
	req_path += "&prompt=" + str_2
	req_path += "&aspect_num=" + (aspect_num + 1)
	req_path += "&mode_num=" + (mode_num + 1)
	req_path += "&quality_num=" + (quality_num + 1) 
	req_path += "&make_amount_num=" + (make_amount_num + 1)
	req_path += "&reference_mode=" + (reference_chk + 1)
	req_path += "&reference_id=" + upfile_group_id
	req_path += "&bg_trans=" + (transparent_chk + 1) 
	req_path += "&output_dir=" + output_dir
	return req_path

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

/*********************************************************/
/* request_api_setup(mesbox_id :int) -> bool
/* *send_dataのセットアップ関数
/*
/* mesbox_id	:int	メッセージボックスのオブジェクトID
/* mesbox_text  :str    メッセージボックスの文字列変数
/*********************************************************/
#modcfunc request_get_setup int int_1, str str_1
	mesbox_id = int_1
	log_mes = str_1

	title "..通信中"
	log_update thismod, server_url + "に接続します...\n"

	// プロンプトの文字列をエンコード
	prompt = linebreak_encode(thismod, prompt_input)
	if prompt = "" {
		log_update thismod, "プロンプトが入力されていません\n"
		return 0
	}

	// リクエスト用URL生成
	curl_url = "\"" + server_url + join_request_param(thismod, GET_ENDPOINT_NAME, prompt) + "\""

	// curlを実行
	received_data = curl_request_GET(thismod, curl_url, CURL_TIMEOUT_SEC)
	if received_data = "" {
		log_update thismod, "curlの実行中にエラーが発生しました\n"
		return 0
	}
	log_update thismod, "curlが実行されました\n"

	// ジョブIDの取得
	job_id = read_json_str(thismod, received_data, "job_id")
	if job_id = "" {
		log_update thismod, "ジョブIDが正しく発行されませんでした\n"
		return 0
	}
	log_update thismod, "job_id: " + job_id + "\n"

	// ジョブステータスの確認
	curl_url = server_url + STATUS_ENDPOINT_NAME + "?job_id=" + job_id
	log_update thismod, "ジョブステータスを確認しています..\n"
	pre_job_mes = ""

	repeat
		await WAIT_TIME_STATUS_CHECK
		received_data = curl_request_GET(thismod, curl_url, CURL_TIMEOUT_SEC)

		if job_status_check(thismod, received_data) = 0{
			// 終了ステータス処理
			final_status = read_json_str(thismod, received_data, "status")
			if final_status = "completed"{
				// 正常終了
				return 1
			}else{
				// 異常終了
				return 0
			}
		}
	loop

#global
