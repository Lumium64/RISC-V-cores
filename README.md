# RISC-V-cores

SystemVerilog で書いた RISC-V の CPU コア集.

*A collection of RISC-V CPU cores written in SystemVerilog.*

## コア一覧

| コア | ISA | 構成 | CPI | Fmax | riscv-tests | 状態 |
|---|---|---|---|---|---|---|
| [rv32i-single](cores/rv32i-single/) | RV32I | 単一サイクル | 1 | 31.26 MHz | `rv32ui` 42/42 PASS | ✅ |
| rv32i-pipe | RV32I | 5 段パイプライン | ― | ― | ― | 予定 |
| rv64i | RV64I | ― | ― | ― | ― | 予定 |
| 拡張付き | M・Zicsr など | ― | ― | ― | ― | 予定 |

- Fmax は Lattice ECP5 LFE5U-25F 向けに Yosys と nextpnr-ecp5 で配置配線した結果である. 条件は各コアの README にある.

## フォルダ構成

```
cores/
└── <コア名>/
    ├── README.md   仕様・ポート・図・計測結果
    ├── rtl/        そのコアに必要な SystemVerilog をすべて含む
    └── images/     アーキテクチャ図
```

各コアのフォルダは**コアごとに独立**している. ALU やデコーダなどの部品もコアごとに持っているので,使いたいコアのフォルダだけをコピーすれば使える.

## ライセンス

[MIT](LICENSE)
