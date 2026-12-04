# rv32i-single ― RV32I 単一サイクル CPU

1 クロックで 1 命令を実行する RV32I の CPU コアである. CPI は常に 1 になる.

![データパス. IF・ID・EX・MEM・WB の 5 つの区画に,PC,命令メモリ,デコーダ,レジスタファイル,即値生成器,ALU,分岐比較器,LSU,書き戻しの MUX が並ぶ](images/datapath.svg)

## 特徴

| 項目 | 内容 |
|---|---|
| ISA | RV32I の 40 命令 |
| 構成 | 単一サイクル |
| リセット | `rst_n` による非同期・負論理のリセット. PC はパラメータ `RESET_PC` から始まる |
| メモリ | 命令とデータで別々のポートを持つ. 読み出しは組み合わせ回路で,書き込みはクロックの立ち上がりで `dmem_wstrb` が示すバイトだけを書く |
| 検証 | riscv-tests の `rv32ui-p-*` のうち `ma_data` を除く 42 個が PASS. シミュレータは Icarus Verilog 12.0 |

### 対応していないもの

| 命令・機能 | このコアでの動き |
|---|---|
| `fence` | 何もしない. 命令とデータを毎サイクル直接メモリから読むので,順序を保証する必要がない |
| `ecall`・`ebreak` | 何もしない. シミュレーションでは,テストベンチが `ecall` を見て止める |
| CSR 命令・`mret` | 何もしない. 例外と割り込みの仕組みはない |
| ワードの境界をまたぐロード・ストア | 対応しない. 4 の倍数でない番地への `lw`・`sw` などは正しく動かない |
| 不正な命令 | デコーダが `illegal` を出すが,コアでは使わず例外にもならない |

## ポート

```systemverilog
module rv32i_core #(
    parameter logic [31:0] RESET_PC = 32'h0000_0000
) (
    input  logic        clk, rst_n,
    output logic [31:0] imem_addr,                // 命令メモリの番地. PC と同じ
    input  logic [31:0] imem_rdata,               // 読んだ命令. 同じサイクルのうちに返す
    output logic [31:0] dmem_addr, dmem_wdata,    // データメモリの番地と書き込みデータ. 番地は 4 の倍数
    output logic [3:0]  dmem_wstrb,               // 書き込むバイト. 0000 なら書き込まない
    input  logic [31:0] dmem_rdata                // 読んだデータ. 同じサイクルのうちに返す
);
```

## モジュール

![モジュールの構成. rv32i_core の下に decoder・regfile・imm_gen・alu・branch_unit・lsu があり,すべて rv32i_pkg の定数を使う](images/modules.svg)

| ファイル | モジュール | 役割 |
|---|---|---|
| `rv32i_pkg.sv` | `rv32i_pkg` | opcode・ALU の演算・即値の形式・MUX の選択などの定数 |
| `rv32i_core.sv` | `rv32i_core` | コア本体. IF・ID・EX・MEM・WB の区画に分けて部品をつなぐ |
| `decoder.sv` | `decoder` | 命令から制御信号を作る |
| `regfile.sv` | `regfile` | x0〜x31 のレジスタ. 読み出し 2 ポート,書き込み 1 ポートで,x0 は常に 0 を読む |
| `imm_gen.sv` | `imm_gen` | I・S・B・U・J 形式の即値を符号拡張して取り出す |
| `alu.sv` | `alu` | 加減算・比較・論理演算・シフト |
| `branch_unit.sv` | `branch_unit` | `beq`〜`bgeu` の分岐条件を判定する |
| `lsu.sv` | `lsu` | ストアのバイト位置合わせとストローブ,ロード値の取り出しと符号拡張 |

## 使い方

`rtl/` のファイルをすべて読み込む. パッケージを使うので,**`rv32i_pkg.sv` を最初に**渡すこと.

```bash
# Verilator での lint
verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module rv32i_core \
  rtl/rv32i_pkg.sv rtl/alu.sv rtl/branch_unit.sv rtl/decoder.sv rtl/imm_gen.sv rtl/lsu.sv rtl/regfile.sv rtl/rv32i_core.sv

# Icarus Verilog でテストベンチ tb.sv と一緒にコンパイルする例
iverilog -g2012 -o sim \
  rtl/rv32i_pkg.sv rtl/alu.sv rtl/branch_unit.sv rtl/decoder.sv rtl/imm_gen.sv rtl/lsu.sv rtl/regfile.sv rtl/rv32i_core.sv tb.sv
```

> Yosys 0.71 は,モジュールの見出しの中に書いた `import rv32i_pkg::*;` を読めない. 合成するときは,各ファイルの `import` を `module` の前に移すこと.

## 性能

| 項目 | 値 |
|---|---|
| CPI | 1 |
| Fmax | **31.26 MHz** |
| ロジック `TRELLIS_COMB` | 5066 |
| フリップフロップ `TRELLIS_FF` | 40 |

計測の条件：

- FPGA：Lattice ECP5 LFE5U-25F,パッケージ CABGA256
- ツール：Yosys 0.71 の `synth_ecp5` と nextpnr-ecp5,シードは 1
- コアに 1 KiB のメモリと出力用のレジスタを付けたトップで合成した. メモリは非同期読み出しで,中身は決めていない
- ロジックとフリップフロップの数は,このメモリと出力用のレジスタを含む

### クリティカルパス

![lw 命令の経路. PC,命令メモリの読み出し,デコーダと即値生成,レジスタファイルの読み出し,ALU での番地の計算,データメモリの読み出し,LSU の並べ替え,書き戻しの MUX,レジスタファイルへの書き込みを 1 サイクルで通り抜ける](images/critical_path.svg)

単一サイクルなので,`lw` が命令を読んでからレジスタに書き戻すまでの経路全体が,1 クロック周期に収まる必要がある. この長い経路が Fmax を決めている.
