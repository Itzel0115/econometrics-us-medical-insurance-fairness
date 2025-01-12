# 計量經濟學期末報告：醫療保險給付預測

本專案為計量經濟學課程期末報告，使用**線性迴歸**與 **遞迴特徵選取（RFE）** 建立醫療保險給付金額（charges）預測模型，並進行殘差分析與模型評估。

---

## 專案結構

```
final/
├── README.md           # 本說明文件
├── run.R               # 便捷執行腳本（從專案根目錄 source("run.R")）
├── data/               # 資料集
│   └── insurance.xlsx  # 醫療保險資料
├── code/               # R 程式碼
│   └── final.R        # 主分析腳本
├── report/             # 報告
│   └── *.pdf          # 期末報告 PDF
└── figures/           # 結果圖表
    ├── Rplot.png      # 殘差分布等圖表
    ├── Rplot0.png
    ├── Rplot02.png
    ├── Rplot03.png
    ├── Rplot04.png
    ├── Rplot1.png
    ├── residuals_distribution.png   # 執行 code/final.R 後產生
    └── actual_vs_predicted.png
```

---

## 資料說明

- **檔案**：`data/insurance.xlsx`
- **變數**（原始欄位對應）：
  - `AGE_AT_END_REF_YR` → age（年齡）
  - `SEX_IDENT_CD` → sex（性別）
  - `CLM_BMI_CD` → bmi（身體質量指數）
  - `KID_IDENT` → children（子女數）
  - `SMOKE_IDENT_CD` → smoker（是否吸菸）
  - `REGION_CD` → region（地區）
  - `CLM_PMT_AMT` → charges（保險給付金額，依變數）

資料經前處理：類別變數轉為虛擬變數、BMI 與 charges 做 Min-Max 標準化、訓練/測試集 7:3 分割。

---

## 分析方法

1. **線性迴歸**：以 charges 為依變數，其餘為自變數。
2. **遞迴特徵選取（RFE）**：以 10 折交叉驗證選取變數，得到精簡模型。
3. **模型精簡**：依 p-value 與 VIF 逐步刪除不顯著或共線性過高的變數。
4. **殘差分析**：殘差分布圖。
5. **模型評估**：R²、調整後 R²、實際值 vs 預測值散佈圖。

---

## 環境與套件

- **R** 建議 4.0+
- 所需套件：`dplyr`, `caret`, `car`, `ggplot2`, `stats`, `readxl`

安裝套件（若尚未安裝）：

```r
install.packages(c("dplyr", "caret", "car", "ggplot2", "readxl"))
```

---

## 如何執行

1. 將本專案 clone 或下載至本機。
2. 在 R 或 RStudio 中**將工作目錄設為專案根目錄**（即包含 `data/`、`code/`、`figures/` 的 `final` 資料夾）。
3. 執行主程式（擇一即可）：

```r
source("run.R")          # 或
source("code/final.R")
```

請先將工作目錄設為專案根目錄（`setwd("你的路徑/final")`），或於 RStudio 開啟專案後執行。

圖表會輸出至 `figures/` 資料夾。

---

## 報告與圖表

- 完整書面說明與實證結果見 **`report/`** 資料夾內之 PDF。
- 分析過程產出之圖表存放於 **`figures/`**，包含殘差分布、實際 vs 預測等。

---

## 上傳至 GitHub

1. 在 [GitHub](https://github.com) 建立新 repository（例如：`econometrics-final`）。
2. 在本機專案目錄開啟終端機，執行：

```bash
git init
git add .
git commit -m "計量經濟學期末報告：醫療保險給付預測"
git branch -M main
git remote add origin https://github.com/你的帳號/你的repo名稱.git
git push -u origin main
```

3. 若報告 PDF 或資料檔較大，可先於 `.gitignore` 中取消註解對應行，再 `git add` 與 `commit`。

---

## 授權與用途

本專案為課程作業用途，請勿未經同意用於商業或再散布。

---
## 聯絡方式

若有問題或建議，可透過 GitHub Issues 或課程聯絡方式提出。

