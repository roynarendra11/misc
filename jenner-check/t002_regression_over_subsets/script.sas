
options symbolgen mprint;

%let dep = QoQ;

/* Input_data.csv inlined so the script runs without the original file path */
data WORK.data;
  infile datalines dsd truncover;
  input QoQ DJIA_QLG_LAG0 SP500_QLG_LAG0 US_GDP_N_QLG_LAG0 US_TYLD10Y_QCH_LAG0 GL_VIXA_QCH_LAG0;
  datalines;
-0.00230464,0.035675951,0.015444832,0.010554297,-0.12,7.77
-0.005380484,-0.046458333,-0.039000669,0.010028664,-0.47,0.62
0.013645902,-0.078535466,-0.104498271,-0.002079605,-0.6,4.01
-0.024327493,-0.0773607,-0.032815024,0.010496895,0.23,-5.47
0.041097439,-0.04498815,-0.092937996,0.001997248,-0.03,4.43
0.097008103,-0.212163293,-0.255622637,-0.018759034,-0.61,33.65
0.004327893,-0.142747686,-0.124071448,-0.011397512,-0.51,-13.72
-0.05470014,0.104492734,0.141629235,-0.002894177,0.57,-11.96
-0.046211173,0.139581775,0.139672078,0.004684924,0.21,-7.58
-0.0201125,0.071110962,0.053414777,0.014300564,-0.06,-2.39
-0.015608579,0.040269104,0.04754671,0.006364717,0.26,-2.77
0.01688671,-0.105047391,-0.126252614,0.013809141,-0.23,6.1
-0.033292767,0.098717876,0.101842157,0.010251373,-0.7,-2.14
0.013610201,0.070619885,0.097124802,0.010613311,0.07,-4.93
0.01421831,0.062136048,0.052810908,0.002948251,0.6,-0.86
0.019652824,0.007649427,-0.003929872,0.01367054,-0.25,-1.06
0.021356662,-0.128857642,-0.154630375,0.006156716,-0.78,12.83
-0.006815381,0.112886143,0.105749339,0.013036848,-0.38,-0.32
-0.055561721,0.078247972,0.113320166,0.014037061,-0.01,-11.67
-0.009965324,-0.025442023,-0.033424269,0.008236997,-0.22,1.71
0.005004971,0.042336053,0.056028067,0.006473433,-0.18,-3.8
0.003564531,-0.02509438,-0.010115542,0.006236204,0.07,0.58
-0.019349381,0.106622682,0.095552371,0.012797599,0.24,-3.22
-0.003809572,0.02245746,0.023367462,0.004113534,0.05,1.37
0.004736845,0.014654399,0.045812324,0.012590277,0.71,-0.62
-0.014730623,0.091338395,0.094574679,0.013816168,0.04,-0.12
0.002592188,-0.007204642,0.012847222,0.001158369,0.01,0.68
-0.011013206,0.022167515,0.045878887,0.018703827,-0.14,-2.11
0.028323862,0.012772727,0.006153866,0.016730792,-0.12,0.35
-0.008953705,0.044761674,0.042971485,0.006676384,-0.22,2.83
-0.008031314,-0.00264051,0.00436174,0.007366917,-0.31,0.69
0.003826098,-0.008848615,-0.002323894,0.01386528,0.2,-2.89
0.04364612,-0.078780227,-0.07188452,0.006007832,0.05,5.67
0.0027728,0.06767994,0.062534561,0.001270257,-0.03,-2.38
0.031784423,0.014816521,0.007700594,0.00297578,-0.27,3.69
-0.020206348,0.01375281,0.018853057,0.012502255,-0.17,-5.06
-0.004651415,0.020873759,0.032530052,0.008488231,-0.19,-2.38
-0.007297706,0.076442216,0.031996558,0.00950805,0.57,0.84
-0.010769892,0.044563078,0.053865025,0.00961682,0.31,-2.42
-0.004985887,0.032678664,0.02536648,0.01020213,-0.18,-0.18
0.00156305,0.048255607,0.038849265,0.011759646,-0.02,-0.61
0.00342342,0.098291658,0.059405101,0.012364471,0.13,-0.58
0.008148165,-0.025239807,-0.012306111,0.010493465,0.39,7.2
-0.0145014,0.00695824,0.028923704,0.018337889,0.16,-2.15
-0.005589859,0.086271206,0.069483236,0.011994271,0.01,-2.49
0.004930341,-0.125936987,-0.150479778,0.009965572,0.1,8.36
;
run;

PROC CONTENTS DATA=WORK.data(drop = QoQ) out=var_names(keep = name) noprint; RUN;

data var_names;
set var_names;
s_no = _n_;
run;

%macro combination(n);

	proc sql;
	create table Var_Comb&n. as
	select
	a1_.*
	
	%do i = 2 %to &n.;
		%put flag1;
		, a&i._.*
	%end;
	
	from var_names(rename = (name = name1 s_no = s_no1)) as a1_
	
	%do i = 2 %to &n.;
			
		%let j = %sysevalf(&i.-1);
		inner join var_names(rename = (name = name&i. s_no = s_no&i.)) as a&i._
		on a&j._.s_no&j. < a&i._.s_no&i.
			
	%end;
	;
	quit;

	proc sort data = Var_comb&n. 
		out = combinations_&n.(drop = 
		
		%do i = 1 %to &n.;
			s_no&i.
		%end;
		); by 

		%do i = 1 %to &n.;
			s_no&i. 
		%end;
	; run;
	
	data combinations_&n.;
	set combinations_&n.;
	str = (name1
		%do i = 2 %to &n.;
			||name&i.
		%end;
	);
	run;
	
%mend;


/* Creating template for storing model parameters */

%macro summDat(n);
	data summary;
	
	format dependent $32. 
	
	%do i = 1 %to &n.;
	indep&i. $72.
	%end;
	
	intercept_est best32.
	
	%do i = 1 %to &n.;
	estimate&i. best32.
	%end;
	
	%do i = 0 %to &n.;
	tval&i. best32.
	%end;
	
	%do i = 0 %to &n.; 
	probt&i. $32.
	%end;
	
	%do i = 1 %to &n.;
	vif&i. best32.
	%end;
	
	rmse best32.
	Rsq	best32.
	adjRsq best32.
	;
	stop;
	run;

%mend;

	
	

%macro reg(var);
	

	%let r = %sysfunc(countw(&var., ' '));
	
	
	ods output FitStatistics = fitstat ParameterEstimates = parstat;
	ods trace on;
	proc reg data= data;
		model &dep. = &var. / vif stb adjrsq rsquare rmse;
	run;
	ods trace off;
	
	
	proc sql noprint;
		select 
		estimate
		,tvalue
		,probt
		,varianceInflation
		into :estimates separated by ' ' 
		, :tvals separated by ' '
		, :probs separated by ' '
		, :vifs separated by ' '
		from parstat;
	quit;
	
	%put &estimates. and &tvals. and &probs. and &vifs.;
	
	
	proc sql noprint;
		select 
		cvalue1
		,cvalue2
		into :rmse separated by ' ' 
		, :rsq separated by ' '
		from fitstat;
	quit;
	
	%put &rmse. and &rsq.;


	data dat;
		
		dependent = put("&dep.",$32.);

		intercept_est = input(scan("&estimates.",1,' '),best32.);
		
		%do i = 1 %to &r.;
		
			%let j = %sysevalf(&i.+1);
			indep&i. = put(scan("&var.", &i.),$72.);
			estimate&i. = input(scan("&estimates.",&j.,' '),best32.);
			vif&i. = input(scan("&vifs.",&j.,' '),best32.);
		
		%end;
		
		
		%do i = 1 %to &r.+1;
		
			%let h = %sysevalf(&i.-1);
			tval&h. = input(scan("&tvals.",&i.,' '),best32.);
			probt&h. = put(scan("&probs.",&i.,' '),$32.);
		
		%end;
		
		
		rmse = input(scan("&rmse.",1,' '),best32.);
		
		Rsq = input(scan("&rsq.",1,' '),best32.);
		AdjRsq = input(scan("&rsq.",2,' '),best32.);
		
			
	run;

	data summary;
		set summary dat;
	run;
	
%mend;

%macro iter(nloop);

	%summDat(&nloop.);

	%do a = 2 %to &nloop.;
		%combination(&a.);
	
	
		data _NULL_;
			if 0 then set combinations_&a. nobs=n;
			call symputx('totalobs',n);
			stop;
		run;
	
		%put no. of observations = &totalobs;
	
		%do x = 1 %to &totalobs;
		
			data _null_;
			set combinations_&a.;
			if _n_ = &x. then call symput("comb", str);
			run;
		
		%reg(&comb.);
		
		%end;
	%end;

	%put &comb.;

%mend;


/*
If you wish to create a maximum combination of 4 put it in %iter call. It will automatically create
the final summary dataset with all combination of variables i.e. 2, 3, and 4 */

%iter(2);
