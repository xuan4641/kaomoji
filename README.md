# 顏語 iPhone 原生鍵盤測試版
此為未簽署、未經 Xcode 編譯驗證的原始碼。包含英文鍵盤、顏文字推薦、收藏、最近、空白鍵長按水平游標移動及英文雙空白句號。尚無完整注音組字、數字鍵或原生觸覺回饋。推薦使用既有網頁詞庫的常見形式與規則變體。

## Windows / GitHub
1. 建立 GitHub repository。私人專案的 macOS 執行可能消耗額度，先確認帳號用量與費用設定。
2. 解壓縮 ZIP，將內部所有檔案（含隱藏的 .github 資料夾）上傳至 repository 根目錄。可用 GitHub 網頁上傳一般檔案，再透過 Add file > Create new file 建立 `.github/workflows/build.yml` 並貼上本專案同名檔案內容。
3. Actions > Build unsigned iPhone IPA > Run workflow。
4. 成功後在 Artifacts 下載 Kaomoji-unsigned，解壓取得 IPA。
5. 透過 AltStore Classic 嘗試簽署安裝，保留鍵盤 extension；免費簽署能否支援此 extension 尚未驗證。不要移除 extension，否則無鍵盤功能。
6. iPhone 設定 > 一般 > 鍵盤 > 鍵盤 > 新增鍵盤。選顏語，透過地球鍵切換。不要求完整取用權限。

若編譯失敗，提供 Actions 日誌。若簽署失敗，提供 AltStore 錯誤。不要提供 Apple 密碼或驗證碼。
