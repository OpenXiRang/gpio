package GpioGen;

import Vector::*;
import RegIf::*;
import Sdm::*;
import Pad::*;
export GpioGen::*;
export Pad::*;
import Jep106::*;
import GpioRegs::*;
import GpioPin::*;

function Reg#(t) roReg(t v) =
  interface Reg;
    method t _read = v;
    method Action _write(t x) = noAction;
  endinterface;

typedef struct {
  Bool     irq;
  Bool     bidir;
  Bool     debounce;
  Bool     atomic;
  Bool     openDrain;
  Bool     adc;
  Bool     dac;
  Bool     padCtl;
  Bit#(32) outMask;
  Bit#(32) inMask;
  Bit#(32) adcMask;
  Bit#(32) dacMask;
} GpioCfg;

interface GpioPins#(numeric type n);
  (* always_ready, always_enabled, prefix = "" *)
  method Action pin_in((* port = "gpio_in" *) Bit#(n) v);
  (* always_ready, result = "gpio_out" *) method Bit#(n) pin_out;
  (* always_ready, result = "gpio_dir" *) method Bit#(n) pin_dir;
endinterface

interface GpioIfc#(numeric type aw, numeric type dw, numeric type n);
  interface RegIf#(aw, dw) regs;
  interface GpioPins#(n)   pins;
  interface PadCtl#(n)     padCtl;
  (* always_ready *) method Bool irq;
endinterface

module mkGpio#(GpioCfg cfg)(GpioIfc#(aw, dw, n))
    provisos (Mul#(TDiv#(dw, 8), 8, dw), Add#(a__, n, dw), Add#(b__, 8, aw),
              Add#(c__, 5, dw), Add#(d__, 8, dw), Add#(e__, 16, dw), Add#(f__, 32, dw), Add#(g__, n, 32));

  GpioRegsIfc#(aw, dw, n) r <- mkGpioRegs(GpioRegsCfg {
    bidir: cfg.bidir, irq: cfg.irq, atomic: cfg.atomic,
    openDrain: cfg.openDrain, adc: cfg.adc, dac: cfg.dac, padCtl: cfg.padCtl
  });

  Reg#(Bit#(n))  prev <- mkReg(0);
  Wire#(Bit#(n)) raw  <- mkBypassWire;

  Reg#(Bit#(n)) atomVal    = roReg(0);
  Reg#(Bool)    atomActive = roReg(False);
  if (cfg.atomic) begin
    atomVal    <- mkReg(0);
    atomActive <- mkReg(False);
    rule latch_atomic;
      Bit#(n) base = atomActive ? atomVal : r.dout;
      if (r.dout_wr) begin
        atomActive <= False;
      end else if (r.dout_set_wr) begin
        atomVal <= base | r.dout_set_wr_val;
        atomActive <= True;
      end else if (r.dout_clr_wr) begin
        atomVal <= base & ~r.dout_clr_wr_val;
        atomActive <= True;
      end else if (r.dout_tgl_wr) begin
        atomVal <= base ^ r.dout_tgl_wr_val;
        atomActive <= True;
      end
    endrule
  end

  Bit#(n) effOut = (cfg.atomic && atomActive) ? atomVal : r.dout;

  Bit#(n) inCap = 0;
  Bit#(n) outCap = 0;
  Bit#(n) adcCap = 0;
  Bit#(n) dacCap = 0;
  for (Integer i = 0; i < valueOf(n); i = i + 1) begin
    if (pinHasIn(cfg.inMask, i)) inCap[i] = 1;
    if (pinHasOut(cfg.outMask, i)) outCap[i] = 1;
    if (cfg.adc && pinHasAdc(cfg.adcMask, i)) adcCap[i] = 1;
    if (cfg.dac && pinHasDac(cfg.dacMask, i)) dacCap[i] = 1;
  end

  if (cfg.debounce) begin
    Reg#(Bit#(n)) s0 <- mkReg(0);
    Reg#(Bit#(n)) s1 <- mkReg(0);
    Reg#(Bit#(n)) s2 <- mkReg(0);
    rule deb;
      Bit#(n) masked = raw & inCap;
      s0 <= masked; s1 <= s0; s2 <= s1;
      if (s0 == s1 && s1 == s2) r.din_in(s2);
    endrule
  end else begin
    rule pass;
      r.din_in(raw & inCap);
    endrule
  end

  Reg#(Bit#(n)) swInjR = roReg(0);
  if (cfg.irq) begin
    swInjR <- mkReg(0);
    rule swIrqLatch;
      swInjR <= r.irq_set_wr ? r.irq_set_wr_val : 0;
    endrule
  end

  rule edgeDetect (cfg.irq);
    prev <= r.din;
    Bit#(n) rise = (r.din ^ prev) & r.din;
    Bit#(n) fall = (r.din ^ prev) & prev;
    Bit#(n) useRise = r.irise | (~r.irise & ~r.ifall);
    Bit#(n) trig = (rise & useRise) | (fall & r.ifall);
    r.ista_set((trig & r.ien & inCap) | swInjR);
  endrule

  Vector#(n, Reg#(Bit#(8))) dacVal = replicate(roReg(0));
  Vector#(n, Reg#(Bit#(8))) dacAcc = replicate(roReg(0));
  Vector#(n, Reg#(Bit#(1))) dacOut = replicate(roReg(0));
  if (cfg.dac) begin
    for (Integer i = 0; i < valueOf(n); i = i + 1) begin
      if (pinHasDac(cfg.dacMask, i)) begin
        dacVal[i] <- mkReg(0);
        dacAcc[i] <- mkReg(0);
        dacOut[i] <- mkReg(0);
      end
    end
    rule dac_step;
      for (Integer i = 0; i < valueOf(n); i = i + 1) begin
        if (pinHasDac(cfg.dacMask, i)) begin
          if (r.dac_val_wr && r.dac_ch == fromInteger(i)) dacVal[i] <= r.dac_val_wr_val;
          if (r.dac_en[i] == 1) begin
            let st = sdm1Step(dacAcc[i], dacVal[i]);
            dacOut[i] <= pack(tpl_1(st));
            dacAcc[i] <= tpl_2(st);
          end else begin
            dacAcc[i] <= 0;
            dacOut[i] <= 0;
          end
        end
      end
    endrule
  end

  Vector#(n, Reg#(Bit#(8))) adcSum = replicate(roReg(0));
  Vector#(n, Reg#(Bit#(8))) adcRes = replicate(roReg(0));
  Reg#(Bit#(8))             adcPhase = roReg(0);
  if (cfg.adc) begin
    adcPhase <- mkReg(0);
    for (Integer i = 0; i < valueOf(n); i = i + 1) begin
      if (pinHasAdc(cfg.adcMask, i)) begin
        adcSum[i] <- mkReg(0);
        adcRes[i] <- mkReg(0);
      end
    end
    rule adc_step;
      adcPhase <= adcPhase + 1;
      for (Integer i = 0; i < valueOf(n); i = i + 1) begin
        if (pinHasAdc(cfg.adcMask, i)) begin
          if (r.adc_en[i] == 1) begin
            Bit#(8) nextSum = cicStep(adcSum[i], raw[i]);
            if (adcPhase == 8'hFF) begin
              adcRes[i] <= nextSum;
              adcSum[i] <= 0;
            end else begin
              adcSum[i] <= nextSum;
            end
          end else begin
            adcSum[i] <= 0;
          end
        end
      end
    endrule
  end

  Bit#(8) n8 = fromInteger(valueOf(n));
  Bit#(32) capBits = {
    n8,
    16'h0000,
    pack(cfg.padCtl), pack(cfg.dac), pack(cfg.adc), pack(cfg.openDrain),
    pack(cfg.atomic), pack(cfg.debounce), pack(cfg.bidir), pack(cfg.irq)
  };

  rule caps;
    r.cap_out_in(outCap);
    r.cap_in_in(inCap);
    Bit#(32) adcCap32 = zeroExtend(adcCap);
    Bit#(32) dacCap32 = zeroExtend(dacCap);
    r.cap_analog_adc_in(truncate(adcCap32));
    r.cap_analog_dac_in(truncate(dacCap32));
    r.arch_id_in(32'h0600_0001);
    r.cap_in(capBits);
    r.version_in(32'h0001_0000);
    if (cfg.adc) begin
      Bit#(8) sel = 0;
      for (Integer i = 0; i < valueOf(n); i = i + 1)
        if (r.adc_ch == fromInteger(i)) sel = adcRes[i];
      r.adc_data_in(zeroExtend(sel));
    end
  endrule

  Bit#(n) dirVec = 0;
  for (Integer i = 0; i < valueOf(n); i = i + 1) begin
    if (!pinHasOut(cfg.outMask, i)) dirVec[i] = 0;
    else if (!pinHasIn(cfg.inMask, i) || !cfg.bidir) dirVec[i] = 1;
    else if (cfg.openDrain && r.od[i] == 1 && effOut[i] == 1) dirVec[i] = 0;
    else dirVec[i] = r.dir[i];
  end

  interface regs = r.regs;
  interface GpioPins pins;
    method Action pin_in(Bit#(n) v); raw <= v; endmethod
    method Bit#(n) pin_out;
      Bit#(n) o = 0;
      for (Integer i = 0; i < valueOf(n); i = i + 1) begin
        if (pinHasOut(cfg.outMask, i)) begin
          if (cfg.dac && pinHasDac(cfg.dacMask, i) && r.dac_en[i] == 1) o[i] = dacOut[i];
          else o[i] = effOut[i];
        end
      end
      return o;
    endmethod
    method Bit#(n) pin_dir = dirVec;
  endinterface
  interface PadCtl padCtl;
    method Bit#(n) ie = inCap;
    method Bit#(n) oe = dirVec;
    method Bit#(n) od = cfg.openDrain ? r.od : 0;
    method Bit#(n) pu = cfg.padCtl ? r.pad_pu : 0;
    method Bit#(n) pd = cfg.padCtl ? r.pad_pd : 0;
    method Bit#(n) schmitt = cfg.padCtl ? r.pad_schmitt : 0;
    method Bit#(TMul#(2, n)) ds = 0;
    method Bit#(n) analog = adcCap | dacCap;
  endinterface
  method Bool irq = cfg.irq ? (r.ista != 0) : False;
endmodule

endpackage
