<div align="center">

<h1>gpio</h1>

<a href="https://github.com/Tape-Out/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v0.3-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BSV+BH-4C6A92?style=flat-square">
<img alt="bus" src="https://img.shields.io/badge/bus-flat-5E81AC?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Bus-neutral GPIO with per-pin direction, atomic set/clear/toggle, open-drain, debounce, edge IRQ, and optional SDM ADC/DAC.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>numPins</code></small></td><td align="center" valign="middle"><small><code>16</code></small></td><td align="center" valign="middle"><small><code>[1, 32]</code></small></td><td align="center" valign="middle"><small>Parameter numPins</small></td></tr>
<tr><td align="center" valign="middle"><small><code>irq</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle irq</small></td></tr>
<tr><td align="center" valign="middle"><small><code>bidir</code></small></td><td align="center" valign="middle"><small><code>True</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle bidir</small></td></tr>
<tr><td align="center" valign="middle"><small><code>debounce</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle debounce</small></td></tr>
<tr><td align="center" valign="middle"><small><code>atomic</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle atomic</small></td></tr>
<tr><td align="center" valign="middle"><small><code>openDrain</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle openDrain</small></td></tr>
<tr><td align="center" valign="middle"><small><code>adc</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle adc</small></td></tr>
<tr><td align="center" valign="middle"><small><code>dac</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle dac</small></td></tr>
<tr><td align="center" valign="middle"><small><code>outMask</code></small></td><td align="center" valign="middle"><small><code>4294967295</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle outMask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>inMask</code></small></td><td align="center" valign="middle"><small><code>4294967295</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle inMask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>adcMask</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle adcMask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>dacMask</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle dacMask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>padCtl</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle padCtl</small></td></tr>
</table>
</div>

<details>
<summary><sub>Register Map</sub></summary>

<br />

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Offset</small></th><th align="center" valign="middle"><small>Register</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>0x000</code></small></td><td align="center" valign="middle"><small><code>dout</code></small></td><td align="center" valign="middle"><small>output data</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x004</code></small></td><td align="center" valign="middle"><small><code>din</code></small></td><td align="center" valign="middle"><small>input sample</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x008</code></small></td><td align="center" valign="middle"><small><code>dir</code></small></td><td align="center" valign="middle"><small>direction, 1 drives out</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x00C</code></small></td><td align="center" valign="middle"><small><code>ien</code></small></td><td align="center" valign="middle"><small>interrupt enable</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x010</code></small></td><td align="center" valign="middle"><small><code>ista</code></small></td><td align="center" valign="middle"><small>interrupt status, write one to clear</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x014</code></small></td><td align="center" valign="middle"><small><code>dout_set</code></small></td><td align="center" valign="middle"><small>atomic bit set mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x018</code></small></td><td align="center" valign="middle"><small><code>dout_clr</code></small></td><td align="center" valign="middle"><small>atomic bit clear mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x01C</code></small></td><td align="center" valign="middle"><small><code>dout_tgl</code></small></td><td align="center" valign="middle"><small>atomic bit toggle mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x020</code></small></td><td align="center" valign="middle"><small><code>od</code></small></td><td align="center" valign="middle"><small>open-drain enable per pin</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x024</code></small></td><td align="center" valign="middle"><small><code>irise</code></small></td><td align="center" valign="middle"><small>rising-edge interrupt enable (default when both irise/ifall are 0)</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x028</code></small></td><td align="center" valign="middle"><small><code>ifall</code></small></td><td align="center" valign="middle"><small>falling-edge interrupt enable</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x02C</code></small></td><td align="center" valign="middle"><small><code>dac_en</code></small></td><td align="center" valign="middle"><small>enable SDM DAC output on pin</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x030</code></small></td><td align="center" valign="middle"><small><code>dac_ch</code></small></td><td align="center" valign="middle"><small>target pin index for dac_val update</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x034</code></small></td><td align="center" valign="middle"><small><code>dac_val</code></small></td><td align="center" valign="middle"><small>8-bit SDM DAC target level for selected dac_ch</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x038</code></small></td><td align="center" valign="middle"><small><code>adc_en</code></small></td><td align="center" valign="middle"><small>enable SDM ADC decimator on pin</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x03C</code></small></td><td align="center" valign="middle"><small><code>adc_ch</code></small></td><td align="center" valign="middle"><small>selected pin index for adc_data readout</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x040</code></small></td><td align="center" valign="middle"><small><code>adc_data</code></small></td><td align="center" valign="middle"><small>8-bit SDM ADC decimated value for adc_ch</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x044</code></small></td><td align="center" valign="middle"><small><code>cap_out</code></small></td><td align="center" valign="middle"><small>compile-time output capability mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x048</code></small></td><td align="center" valign="middle"><small><code>cap_in</code></small></td><td align="center" valign="middle"><small>compile-time input capability mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x04C</code></small></td><td align="center" valign="middle"><small><code>cap_analog</code></small></td><td align="center" valign="middle"><small>compile-time ADC (15:0) and DAC (31:16) capability masks</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x050</code></small></td><td align="center" valign="middle"><small><code>irq_set</code></small></td><td align="center" valign="middle"><small>software interrupt test injection (W1S pulse)</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x054</code></small></td><td align="center" valign="middle"><small><code>pad_pu</code></small></td><td align="center" valign="middle"><small>pull-up enable per pin</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x058</code></small></td><td align="center" valign="middle"><small><code>pad_pd</code></small></td><td align="center" valign="middle"><small>pull-down enable per pin</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x05C</code></small></td><td align="center" valign="middle"><small><code>pad_schmitt</code></small></td><td align="center" valign="middle"><small>schmitt trigger enable per pin</small></td></tr>
</table>
</div>

</details>

<hr>

<h3>Usage</h3>

```console
$ ran lint gpio
$ ran test gpio
$ ran export gpio -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
