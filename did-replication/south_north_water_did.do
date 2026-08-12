/*
============================================================
  南水北调 DID 论文复刻 - 课堂展示用
  论文：谢泽宇等(2023)《数量经济技术经济研究》第9期
  主题：南水北调中线工程通水对受水县经济发展的影响
  方法：DID（双重差分），双向固定效应
  数据：2009-2020年京津冀豫县级面板（论文官网附件）
============================================================

  运行前提：
  1. 安装 ado 包：ssc install reghdfe ftools sdid parmest coefplot estout logout
  2. 数据文件放在本 do-file 同级的 data/ 目录

  展示流程（约8分钟）：
  1. 论文简介       ~1 min   （PPT讲解，不跑代码）
  2. DID模型设定    ~1.5 min （PPT讲解 + 展示代码）
  3. 基准回归       ~1.5 min （跑表1，讲结果）
  4. 平行趋势检验   ~1 min   （跑事件研究，看图）
  5. 稳健性检验     ~1 min   （跑表2-3，快速过）
  6. 机制分析       ~1 min   （跑表4-6，讲因果链）
  7. 总结           ~0.5 min （PPT讲解）
*/

* ============ 第零步：环境准备 ============
* 数据目录（改成你存放 data/ 的路径）
global data_dir "C:\path\to\did-replication"

cd "$data_dir\data"

* 安装必要的ado包（首次运行需要，之后可注释掉）
* ssc install reghdfe
* ssc install ftools
* ssc install sdid
* ssc install parmest
* ssc install coefplot
* ssc install estout
* ssc install logout

* ============ 表1：基准回归 ============
* 讲解要点：iftoneShui的系数就是DID的β₁，即政策效应

use "baseline.dta", clear

* (1) 夜间灯光 - 无控制变量
reghdfe logLN均值 iftoneShui if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store LN均值

* (2) 夜间灯光 - 加控制变量
reghdfe logLN均值 iftoneShui 平均风速 平均气温 降水量 if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store LN均值con

* (3) 不透水面积 - 无控制变量
reghdfe whuVALUE_8Rate iftoneShui if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store VALUE8Rate

* (4) 不透水面积 - 加控制变量
reghdfe whuVALUE_8Rate iftoneShui 平均风速 平均气温 降水量 c.logLN均值2009#i.year ///
    if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store VALUE8Ratecon

* 输出结果表
esttab LN均值 LN均值con VALUE8Rate VALUE8Ratecon, ///
    b(%9.3f) se(%9.3f) obslast ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    sca(r2 r2_w) compress nogap

* ============ 平行趋势检验（事件研究法）============
* 讲解要点：政策前系数不显著=平行趋势成立，政策后系数增大=效应递增

use "baseline.dta", clear

* 生成各期虚拟变量（以pre_1为基准期）
forvalues i = 6(-1)1 {
    gen pre_`i' = (NsPolicy == -`i') & 中线受水区 == 1
}
forvalues i = 0(1)5 {
    gen post_`i' = (NsPolicy == `i') & 中线受水区 == 1
}
replace pre_1 = 0  // 基准期归零

* 事件研究回归
reghdfe logLN均值 pre_6-post_5 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year c.logLN均值2009#i.year) vce(cluster county)

* 绘制事件研究图
parmest, format(estimate min95 max95 %8.3f p %8.3f) ///
    saving("es-logLN均值.dta", replace)

use "es-logLN均值.dta", clear
keep if ustrregexm(parm, "pre|post")
gen num = _n
gen minus = num if ustrregexm(parm, "o.pre_1")
fillmissing minus
gen id = num - minus - 1
egen average = mean(estimate) if id < -1
fillmissing average

replace estimate = estimate - average
gen ul = estimate + stderr * 1.96
gen ll = estimate - stderr * 1.96
for var estimate ul ll: replace X = 0 if mi(t)

#delimit ;
two (rcap ul ll id, lstyle(ci))
   ||(scatter estimate id, mstyle(p1)),
    xtitle("相对政策年份")
    yline(0)
    xline(-1, lp(dash) lc(black))
    xlabel(-6(1)6)
    xlabel(, grid)
    ytitle("夜间灯光亮度均值变化")
    ylabel(, grid format(%4.2f))
    legend(off)
    graphregion(color(white))
    plotregion(lcolor(black));
#delimit cr
graph export "es-logLN均值.png", width(1000) replace

* ============ 表2：更换样本（稳健性）============
* 说明：删北京、删南阳、扩大到华北，结果均稳健

use "baseline.dta", clear

* 删北京
reghdfe logLN均值 iftoneShui 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009 & city != 364, ///
    absorb(county year) vce(cluster county)
est store LNBeiJing

* 删南阳
reghdfe logLN均值 iftoneShui 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009 & city != 215, ///
    absorb(county year) vce(cluster county)
est store logLN均值_Nanyang

* 扩大到华北
reghdfe logLN均值 iftoneShui 平均风速 平均气温 降水量 ///
    if (中线受水省 == 1 | 华北地区 == 1) & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store LNHuaBei

esttab LNBeiJing logLN均值_Nanyang LNHuaBei, ///
    b(%9.3f) se(%9.3f) obslast ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    sca(r2 r2_w) compress nogap

* ============ 表3：排除其他政策干扰 + 安慰剂 ============

* 剔除干渠经过县
reghdfe logLN均值 iftoneShui 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & 中线干渠经过县 == 0 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store LN均值con_删干渠

* 安慰剂检验（干渠经过但非受水县作为假想处理组）
reghdfe logLN均值 iftoneShui1 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & 中线受水区 == 0 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store LN均值con_安慰剂检验

esttab LN均值con_删干渠 LN均值con_安慰剂检验, ///
    b(%9.3f) se(%9.3f) obslast ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    sca(r2 r2_w) compress nogap

* ============ 表4：水资源约束缓解（机制1）============
* 讲解：通水后地下水位增长率显著提高 → 验证了水资源约束缓解

use "underwater.dta", clear

reghdfe growth地下水 iftoneShui 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store growth地下水co

esttab growth地下水co, ///
    b(%9.3f) se(%9.3f) obslast ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    sca(r2 r2_w) compress nogap

* ============ 表5：水资源约束缓解对经济发展（机制2）============

use "underwater_econ.dta", clear

reghdfe growthwhuVALUE_8Rate c.地下水差18_09#c.iftoneShui ///
    c.地下水差18_09#c.post c.post#c.treat ///
    c.logLN均值2009#i.year 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store growthwhuVALUE_8Rate_dddco

esttab growthwhuVALUE_8Rate_dddco, ///
    b(%9.3f) se(%9.3f) obslast ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    sca(r2 r2_w) compress nogap

* ============ 表6：企业进入效应（机制3）============
* 讲解：通水后企业注册数显著增加 → 经济活力提升

use "firm.dta", clear

reghdfe num iftoneShui 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store num

reghdfe 注资企业数 iftoneShui 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store 注资企业数

reghdfe 参保企业数 iftoneShui 平均风速 平均气温 降水量 ///
    if 中线受水省 == 1 & year >= 2009, ///
    absorb(county year) vce(cluster county)
est store 参保企业数

esttab num 注资企业数 参保企业数, ///
    b(%9.3f) se(%9.3f) obslast ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    sca(r2 r2_w) compress nogap

* ============ 完成 ============
di as text "========================================="
di as text "  复刻完成！对照PPT讲解即可"
di as text "========================================="
