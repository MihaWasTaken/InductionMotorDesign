%% Zadani podaci %%

Pn = 1000;           %[kW]
Un = 6000;           %[V]
fn = 50;             %[Hz]
nsm = 1500;          %[min^(-1)]
tmp_okoline = 40;    %[°C]
m = 3;               %broj faza statora
sn = 0.01;           %pretpostavljeno nazivno klizanje

%% Promjer provrta i duljina zeljeza %%

p = (60*fn)/nsm;                  %broj pari polova
tau_p = 0.44;                     %ocitani polni korak prema broju pari polova i snazi [m]
D_u = (2*p*tau_p)/pi;             %potreban unutarnji promjer provrta statora [m]
D_u = 0.56;
D_v = D_u * 1.6;                 %potreban vanjski promjer provrta statora - u prvoj iteraciji se mnozi sa faktorom (1.5-1.6) [m], prvo bio 1.55
C = 1.7;                          %Essonova konstanta ocitana iz grafova (sl 4.6. u prirucniku)
l_fe = (Pn)/((D_v)^2 * C * nsm);  %duljina statorskog paketa zeljeza [m]
a = 80;                           %duljina dionog paketa [mm]
n_k = round(l_fe/(a*10^(-3)) - 1);         %broj rashladnih kanala
delta = 1.75;                     %duljina zracnog raspora [mm] (slika 4.10)
b_k = 10;                         %sirina dionih rashladnih kanala [mm]

%% Izbor oblika i broja utora %%

q_1 = 5;                           %broj utora po polu i fazi statora
%tau_u = 29.33;                    %utorski korak [mm]
%N_s = round(D_u*pi/(tau_u * 10^(-3))); %broj utora statora
N_s = 2 * p * m * q_1;
tau_u = (D_u * pi * 10^3)/(N_s);
N_r = 76;                              %broj utora rotora (tablica 6.3)

%% Statorski namot %%

tau_p = N_s/(2*p);                %polni korak izrazen brojem utorskih koraka
y = 12;                           %korak namatanja
alfa_el = p*(360/N_s);            %elektricni kut izmedju dva utora [°]
q_s = N_s/(2*p*m);                %broj utora statora po polu i fazi
f_zs = (sind(alfa_el*q_s/2))/(q_s*sind(alfa_el/2));   %zonski faktor namota statora
f_ts = sind(y/tau_p*90);          %tetivni faktor namota statora
f_ns = f_zs * f_ts;               %ukupni faktor namota statora

B_delta_m = 0.8;                  %amplituda magnetske indukcije u zracnom rasporu [T]
psi = (D_u*l_fe*B_delta_m)/p;     %tok u zracnome rasporu [Vs]
cos_phi = 0.925;                  %faktor snage stroja (slika 7.3)
K_delta = 0.988;                  %faktor smanjenja induciranog napona (tablica 7.1)
E_10 = (K_delta * Un)/sqrt(3);              %inducirani napon (spoj zvijezda)
z_1 = round((45e-2*E_10)/(psi*f_ns*fn)); %br vodica po jednoj fazi - pomocni
a_1 = 1;                          %broj paralelnih grana
z_u1 = (m*z_1*a_1)/N_s;           %broj vodica u utoru
z_u1 = 16;                         %zaokruzeno na 16
z_1 = (z_u1 * N_s)/(m*a_1);        %korigirani br vodica po fazi

psi_korigirani = (45*10^(-2)*E_10)/(fn*f_ns*z_1);
B_delta_m_korigirani = (psi_korigirani*p)/(D_u*l_fe);
gamma_1 = 5.5;                    %gustoca struje (tablica 5.2) [A/mm^2]
eta = 0.975;                      %korisnost motora
I_f1 = (Pn*10^3)/(3*(Un)/(sqrt(3))*cos_phi*eta); %nazivna fazna struja motora (spoj trokut) [A]
q_v1 = I_f1/(a_1 * gamma_1);         %ukupni potreban presjek jednog vodica [mm^2]
q_v1 = 21.54;                        %ocitani presjek vodica iz tvornice [mm^2]
F_cu1 = z_u1 * q_v1;              %ukupan presjek bakra u utoru [mm^2]
f_cu = 0.44;                      %faktor punjenja utora bakrom (tablica 7.2)

h_u1 = 94.1;                       %visina utora [mm]
b_u1 = 17.2;                      %sirina utora [mm]
h_cu1 = 35.6+2.1;                 %visina jednog sloja bakra u utoru [mm]
h_a1 = 4+3.6+0.3+0.3;             %razmak izmedju dva sloja bakra u utoru [mm] (slika 9.1)
h_b = 8.8;                        %razmak izmedju dna utora i prvog sloja bakra [mm] (slika 9.1)
h_u1_do_klina = h_u1 - 5 - 0.5;           %visina utora do klina

beta = y/tau_p;                     %skracenje svitka
d_1 = 6.5;                        %razmak izmedju svitaka u glavi (tablica 7.4.) [mm]
A_1 = 60;                         %konstanta (tablica 7.4) [mm]
l_g1 = (pi*(D_u*10^3+h_u1)*beta)/(2*p*sqrt(1-((b_u1+d_1)/(tau_u))^2)) + 2*A_1 + 1.6*h_u1_do_klina;  %duljina glave namota [mm]
l = l_fe*10^(3) + n_k*b_k;               %duljina vodica u paketu statora (zeljezo + rashladni kanali) [mm]
F_u1 = h_u1 * b_u1;               %povrsina statorskog utora [mm^2]

%% Rotorski namot %%

E_20 = E_10/(z_1*f_ns);           %inducirani napon u jednom stapu rotora u p.h. [V]
I_s = (Pn*10^(3)*(1+0.015))/(N_r*E_20*(1-sn)); %priblizna vrijednost struje u stapu kaveza [A]
I_pr = I_s * (N_r)/(2*p*pi);      %struja u kratkospojnom prstenu [A]
gamma_2 = gamma_1 * 1.15;        %gustoca struje u stapu rotora (15% veca od struje statora) [A/mm^2]
q_stapa = I_s/gamma_2;           %presjek stapa [mm^2]
q_stapa = 182;                   %zaokruzeni presjek stapa za racun [mm^2]
gamma_prstena = 5;               %gustoca struje u kratkospojnom prstenu [A/mm^2]
q_prstena = I_pr/gamma_prstena;  %presjek prstena [mm^2]
q_prstena = 1400;                %odabrani presjek prstena [mm^2]
h_prstena = 50;                  %visina prstena [mm]
d_prstena = 28;                  %sirina prstena [mm]

b_0r = 3.5;                       %sirina otvora utora [mm]
b_ur = 7;                         %sirina donjeg dijela utora [mm]
b_cur = 5;                        %sirina stapa u utoru [mm]
h_0r = 0.3;                       %razmak izmedju otvora i utora [mm]
h_cur = 35;                       %visina stapa u utoru [mm]
h_1r = 0.2;                       %prostor izmedju utora i stapa u visini [mm]
h_ur = h_0r+2*h_1r+h_cur;         %ukupna visina utora [mm]

%% Proracun magnetskog kruga 

%izracun magnetskog napona u zracnom rasporu
b_1 = (b_u1)^2/(b_u1 + 5*delta); %pomocna konstanta za izracun Carterovog faktora za stator
k_c1 = (tau_u)/(tau_u - b_1);    %Carterov faktor za stator
b_2 = (b_0r)^2/(b_0r + 5*delta); %pomocna konstanta za izracun Carterovog faktora za rotor
tau_ur = (D_u*10^(3)*pi)/N_r;            %utorski korak rotora [mm]
k_c2 = (tau_ur)/(tau_ur - b_2);  %Carterov faktor za rotor

V_delta = 0.8 * 10^6 * k_c1 * k_c2 *delta*10^(-3)*B_delta_m_korigirani;

%izracun magnetskog napona u zubima statora
k_fe = 0.95;                     %faktor punjena zeljeza
b_z1 = (D_u * 10 ^(3) +(2*h_u1)/3)/(N_s) * pi - b_u1;  %sirina zuba za odabrani utor [mm]
B_z1_prividna = (B_delta_m_korigirani*tau_u)/(k_fe*b_z1); 
H_z1 = 2300;                     % ocitana jakost magnetskog polja u zubu,slika 8.6 [A/m]
k_z1 = (tau_u - k_fe*b_z1)/(k_fe*b_z1);  %odnos presjeka zraka prema presjeku zeljeza zuba
B_z1_stvarna = B_z1_prividna - 0.4e-6 * pi * k_z1 * H_z1; %stvarna indukcija u zubu [T] 

V_z1 = H_z1 * h_u1 * 10 ^(-3);

%izracun magnetskog napona u zubima rotora
D_2 = D_u * 10 ^ (3) - delta;
b_z2 = (D_2 - (2*(2*h_ur+h_0r))/3)/(N_r) * pi - b_ur;
B_z2_prividna = (B_delta_m_korigirani * tau_ur)/(k_fe * b_z2); %amplituda prividne indukcije u zubu rotora  [T]
H_z2 = 360;     %ocitana jakost magnetskog polja u zubu, slika 8.6 [A/m]

V_z2 = H_z2 * (h_ur - h_0r) * 10 ^ (-3);   %pad magnetskog napona u prvom dijelu zuba rotora [A]

K_z = (V_delta + V_z1 + V_z2)/V_delta; %faktor zasicenja
alfa_1 = 0.645;     %faktor ocitan sa slike 8.5

%izracun magnetskog napona u jarmu statora

h_j1 = 0.5 * (D_v * 10 ^(3) - (D_u * 10^(3) + 2 * h_u1));  %visina jarma statora [mm]
B_j1 = psi_korigirani/ (2*k_fe*h_j1*l_fe*10^(-3));                    %amplituda mag. indukcije u jarmu statora [T]
K_j1 = 0.29;                                               %faktor rasporeda polja u jarmu statora, tablica 8.1
l_j1 = ((D_v*10^(3)-h_j1)*pi)/(4*p) + 0.3*h_j1;            %srednja duljina silnice u jarmu statora [mm]
H_j1 = 2400;                                                %ocitana vrijednost jakosti magnetskog polja, slika 8.6 [A/m]

V_j1 = H_j1 * l_j1 * K_j1 * 10 ^ (-3);                     %pad magnetskog napona u jarmu statora [A]

%izracun magnetskog napona u jarmu rotora

D_2 = D_u * 10 ^ (3) - delta;                             %vanjski promjer rotora [mm]
D_ur = 140;                                               %unutarnji promjer rotora [mm] 
h_j2 = (D_2 - 2*h_ur - D_ur)/2;                          %visina jarma rotora [mm] 
B_j2 = psi_korigirani/ (2*k_fe*h_j2*l_fe*10^(-3));                   %amplituda indukcije u jarmu rotora [T]
H_j2 = 52;                                               %jakost magnetskog polja u jarmu rotora [A/m]
l_j2 = ((D_ur + h_j2)*pi)/(4*p) + 0.3*h_j2;                   %srednja duljina silnice u jarmu rotora [mm]
K_j2 = K_j1;                                               %faktor rasporeda polja u jarmu rotora

V_j2 = H_j2 * l_j2 * K_j2 * 10 ^ (-3);                    %pad magnetskog napona u jarmu rotora

V_ukupni = V_delta + V_z1 + V_z2 + V_j1 + V_j2;           %ukupna vrijednost potrebnog protjecanja za jednu polovinu puta silnice [A]

I_mi = (2*p*V_ukupni)/(1.35*z_1*f_ns);                    %struja magnetiziranja po fazi [A]

%% Proracun gubitaka u stroju

%proracun gubitaka u zubima statora
gama_fe = 7750;                                           %specificna masa zeljeznih limova [kg/m^3]
m_Fez1 = (((D_u * 10^(3) + 2*h_u1)^2 - (D_u * 10^(3))^2) * pi/4 - N_s*F_u1) * l_fe * k_fe * gama_fe * 10^(-6);  %masa zubi statora [kg]
Kp = 1.5;                                                 %faktor povecanja gubitaka zbog obrade limova
V_10 = 2.4;                                               %gubici u W/kg kod indukcije 1 T
P_Fez1 = V_10 * Kp * (fn/50)^(4/3) * B_z1_stvarna^(2) * m_Fez1; %gubici u zubima statora [W]

%proracun gubitaka u jarmu statora
m_Fej = ((D_v * 10 ^ (3))^2 - (D_u * 10^(3) + 2*h_u1)^2) * (pi)/(4) * k_fe * l_fe * gama_fe * 10^(-6);  %masa jarma statora [kg]
P_Fej = V_10 * Kp * (fn/50)^(4/3) * B_j1^2 * m_Fej;        %gubici u jarmu statora [W]

%proracun povrsinskih gubitaka u statoru i rotoru
omjer_za_betu_stator = b_u1/delta;
omjer_za_betu_rotor = b_0r/delta;
beta_1 = 0.39;                                            %koeficijent kao funkcija omjera sirine utora i debljine zracnog raspora (slika 8.7)
beta_2 = 0.15;                                            %koeficijent kao funkcija omjera sirine utora i debljine zracnog raspora (slika 8.7)
P_pov1 = 4 * D_u * l_fe * (tau_u-b_u1)/tau_u * (N_r*nsm/10000)^(1.5) *(B_delta_m_korigirani*k_c2*beta_2*tau_ur*10^(-3))^2 * 10^6; %povrsinski gubici u statoru [W]
P_pov2 = 4 * D_u * l_fe * (tau_ur-b_0r)/tau_ur * (N_s*nsm/10000)^(1.5) *(B_delta_m_korigirani*k_c1*beta_1*tau_u*10^(-3))^2 * 10^6; %povrsinski gubici u rotoru [W]

%proracun pulsacijskih gubitaka u statoru i rotoru
gama_2 = (b_0r)^2/(b_0r*delta+5*delta^2);                 %koeficijent pulsacija za racunanje pulsacijskih gubitaka u statoru
B_p1 = (gama_2 * delta)/(2*tau_u) * B_z1_stvarna;         %amplituda pulsacije indukcije u zubu statora [T]
P_pul1 = 0.05*((N_r*nsm*B_p1)/1000)^2*m_Fez1;             %pulsacijski gubici u statoru [W]
gama_1 = (b_u1)^2/(b_u1*delta+5*delta^2);                 %koeficijent pulsacija za racunanje pulsacijskih gubitaka u rotoru
H_z2 = V_z2/(h_ur * 10^(-3));                            %ekvivalentna jakost magnetskog polja u zubu potrebna za odredjivanje vrijednosti magnetske undukcije u zubu [A/m]
B_z2 = 1.3;                                              %vrijednost magnetske indukcije u zubu rotora ocitana sa slike 8.6
B_p2 = (gama_1*delta)/(2*tau_ur) * B_z2;                  %amplituda pulsacije indukcije u zubu rotora [T]
F_u2 = h_ur*b_ur;                                %povrsina rotorskog utora (povrsina trapeza) [mm^2]
m_Fez2 = (((D_u * 10^(3) - 2* delta)^2 - (D_u*10^(3) - 2*delta -2*h_ur)^2) * pi/4 - N_r*F_u2) * l_fe * k_fe * gama_fe * 10^(-6); %masa rotorskih zuba [kg]
P_pul2 = 0.05*((N_s*nsm*B_p2)/1000)^2*m_Fez2;             %pulzacijski gubici u rotoru [W]

% Prazni hod
P_fe = P_Fez1 + P_Fej + P_pov1 + P_pov2 + P_pul1 + P_pul2;  %ukupni gubici u zeljezu stroja [W]
P_meh = (1.15*Pn*10^3)/100;                               %ukupni mehanicki gubici u stroju [W] (slika 8.8)
l_v1 = (l+l_g1)*10^(-3);                                  %duljina vodica statorskog namota [m]
K_t = 1.41;                                               %konstanta povecanja otpora za bakar (klasa F)
R_1t = (z_1*l_v1)/(57*q_v1*a_1)*K_t;                      %radni otpor jedne faze statorskog namota u toplom stanju [ohm/fazi]
P_cu0 = 3*I_mi^2*R_1t;                                    %gubici u namotu statora [W]
P_0 = P_fe + P_meh + P_cu0;                               %ukupni gubici praznoga hoda [W]
I_0r = P_0/(sqrt(3)*Un);                                        %radna komponenta struje kratkog spoja [A]
I_0 = sqrt(I_mi^2+I_0r^2);                                %ukupna struja praznog hoda [A]
faktor_snage_0 = I_0r/I_0;                                %faktor snage stroja u ph
fazni_pomak = acosd(faktor_snage_0);                      %fazni pomak u ph

%% Rasipne reaktancije

%rasipna vodljivost utora statora
k_y = (3*beta+1)/4;                                       %faktor kojim se u obzir uzima utjecaj dvoslojnog namota na rasipno polje utora 
lambda_u = (h_cu1/(2*b_u1) + h_b/b_u1) * k_y + h_cu1/(6*b_u1) + h_a1/(4*b_u1);  %specificna rasipna vodljivost jednog utora statora 
big_lambda_u1 = lambda_u * l_fe *0.4*pi*10^(-6);            %ukupna rasipna vodljivost utora statora [Vs/A]

%rasipna vodljivost glave namota statora
tau_u1 = ((D_u*10^3+h_u1)*pi)/N_s;                           %utorski korak nah_pr sredini visine utora[mm]
m = (y*tau_u1*(b_u1+d_1))/(2*sqrt(tau_u1^2-(b_u1+d_1)^2)); %istak glave statora[mm]
big_lambda_g1 = 1.13*(f_ts)^2*(A_1+0.5*m)*10^(-3)*q_s*0.4*pi*10^(-6); %ukupna rasipna vodljivost glave namota statora [Vs/A]

%rasipna vodljivost glave zuba
lambda_z = (1/(16*delta)) * ((tau_u-(b_u1+b_0r))*N_s/N_r + tau_ur - (b_u1+b_0r)); %specificna rasipna vodljivost glave zuba za stator i rotor
big_lambda_z1 = l_fe*k_y*lambda_z/2 *0.4*pi*10^(-6);       %ukupna rasipna vodljivost glave zuba statora [Vs/A]

X_1 = 12.56*fn*p*q_s*(z_u1/a_1)^(2)*(big_lambda_u1 + big_lambda_g1 + big_lambda_z1);    %rasipna reaktancija statora po jednoj fazi [Ohm]
E_10_provjera = Un/sqrt(3) - I_mi*X_1;       %provjera induciranog napona sa X_1, ako se razlikuje za vise od 3% od E_10, ponoviti proracun

%% Proracun kaveznog rotora

D_pr = 550;                        %odabrani promjer kratkospojnog prstena [mm]
D_pr_sr = D_pr - h_prstena;         %srednji promjer kratkospojnog prstena [mm]
l_pr = (D_pr_sr*pi)/N_r;            %duljina segmenta prstena izmedju susjednih stapova po srednjem promjeru prstena [mm]
alfa = (2*p*pi)/N_r;                %koeficijent koji omogucava algebarsko zbrajanje otpora stapa i prstena
K_t = 1.41;                         %koeficijent povecanja otpora u odnosu na temp. 20 stupnjeva (tablica 9.1)
kappa = 55;                         %el. vodljivost materijala prstena na 20 stupnjeva (tablica 9.2) [Sm/mm^2]
R_pr = (2*K_t*l_pr*10^(-3))/(alfa^2*kappa*q_prstena);  %otpor prstena [Ohm]
l_e = 2*150;                         %duljina u zraku sa strane paketa [mm]
l_stapa = l_fe*10^(3) + n_k*b_k + l_e;     %ukupna duljina stapa [mm]
l_0 = n_k*b_k + l_e;                %duljina stapa izvan zeljeza [mm]
R_sto = (l_stapa*10^(-3)*K_t)/(q_stapa*kappa);    %fiktivni radni otpor stapa kada nema potiskivanja struje [Ohm]
T = (h_cur*10^(-1))/(50) * sqrt((b_cur)/(b_ur)*fn*1*(kappa)/(K_t)); %brojna visina stapa za ocitavanje omjera radnih otpora
omjer_str = 1;                        %omjer stranica trapeza za ocitavanje omjera radnih otpora
omj_r_otpor = 2.5;                                %omjer radnih otpora ocitan sa slike 9.6
R_sk = (K_t)/(q_stapa*kappa) * (l_fe*omj_r_otpor+l_0*10^(-3)); %stvarni otpor stapa u K.S. [Ohm]

%rasipne vodljivosti i reaktancije utora
lambda_u_0 = (h_cur)/(3*b_ur) + (h_0r)/(b_0r);  %specificna vodljivost utora rotora bez potiskivanja struje
big_lambda_u_0 = l_fe * lambda_u_0 * 0.4 * pi *10^(-6);  %fiktivna vodljivost utora rotora bez potiskivanja struje [Vs/A]

zeta = 0.58;                        %faktor ocitan iz slike 9.11.
lambda_u_k = (h_cur)/(3*b_ur) * zeta + (h_0r)/(b_0r);  %specificna vodljivost utora rotora sa potiskivanjem struje

big_lambda_u_k = l_fe * lambda_u_k * 0.4 * pi *10^(-6); %stvarna vodljivost utora rotora sa potiskivanjem struje [Vs/A]

%rasipna vodljivost prstena
big_lambda_pr = (2.3*D_pr_sr*10^(-3))/(N_r*alfa^2) * log10((2.3*D_pr_sr*10^(-3))/((h_prstena+d_prstena)*10^(-3)))*0.4*pi*10^(-6); %rasipna vodljivost prstena [Vs/A]

%rasipna vodljivost glave zuba rotora
big_lambda_z2 = (lambda_z*N_r*l_fe*0.4*pi*10^(-6))/(2*f_ns*N_s);  %rasipna vodljivost zuba rotora [Vs/A]

K_r = 3*(z_1*f_ns)^2/N_r;             %faktor redukcije rotorskog otpora i reaktancije na statorsku stranu
X_r0 = 6.3*fn*K_r*(big_lambda_u_0+big_lambda_pr+big_lambda_z2); %rasipna reaktancija rotora bez utjecaja potiskivanja reducirana na statorsku stranu[Ohm]
X_rk = 6.3*fn*K_r*(big_lambda_u_k+big_lambda_pr+big_lambda_z2); %rasipna reaktancija rotora sa utjecajem potiskivanja reducirana na statorsku stranu [Ohm]

R_20 = K_r * (R_sto + R_pr);             %ukupni (fiktivni) radni otpor rotora reduciran na stator [Ohm]
R_2k = K_r * (R_sk + R_pr);              %ukupni (stvarni) radni otpor rotora reduciran na stator [Ohm]

%fiktivna struja kratkog spoja 
R_k0 =  R_1t + R_20;                  %ukupni radni otpor kaveznog motora u kratkom spoju (fiktivni) [Ohm]
X_k01 = X_1 + X_r0;                   %ukupna reaktancija kaveznog motora u kratkom spoju (fiktivna) [Ohm]
I_k0i = (E_10)/(X_k01) + I_mi;        %idealna struja kratkog spoja [A]
X_k0 = E_10/I_k0i;                    %reaktancija kratkog spoja po fazi [Ohm]
tangens_psi_k_0 = X_k0/R_k0;            %tangens od psi_k
cos_psi_k = 1/(sqrt(1+tangens_psi_k_0^2));  %kosinus od psi_k
I_k0 = I_k0i*cos_psi_k*tangens_psi_k_0; %stvarna struja kratkog spoja po fazi [A]

%stvarna struja kratkog spoja (ukljuceno potiskivanje)
R_k =  R_1t + R_2k;                  %ukupni radni otpor kaveznog motora u kratkom spoju (stvarni) [Ohm]
X_ki = X_1 + X_rk;                   %ukupna reaktancija kaveznog motora u kratkom spoju (stvarna) [Ohm]
I_ki = (E_10)/(X_ki) + I_mi;        %idealna struja kratkog spoja [A]
X_k = E_10/I_ki;                    %reaktancija kratkog spoja po fazi [Ohm]
tangens_psi_k = X_k/R_k;            %tangens od psi_k
cos_psi_k = 1/(sqrt(1+tangens_psi_k^2));  %kosinus od psi_k
I_k = I_ki*cos_psi_k*tangens_psi_k; %stvarna struja kratkog spoja po fazi [A]


%% Gubici i korisnost motora

P_cu1 = 3*I_f1^2*R_1t;              %gubici u namotu statora [W]
phi = acosd(cos_phi);               %kut izmedju napona i struje statora [stupnjevi]
E_r = Un/sqrt(3) - I_f1*X_1*sind(phi) - I_f1*R_1t*cosd(phi);    %radni dio induciranog napona statora [V]
E_x = I_f1*X_1*cosd(phi) - I_f1*R_1t*sind(phi);         %jalovi dio induciranog napona statora [V]
E_1 = sqrt(E_r^2+E_x^2);                              %inducirani napon statora pri nazivnom opterecenju [V]
E_2 = E_1/(z_1*f_ns);                                 %inducirani napon rotora pri nazivnom opterecenju [V]
sn = 0.01;                         %pretpostavljeno nazivno klizanje od 1%
cos_phi_2 = 1;                     %pretpostavljen faktor snage na strani tereta pri nazivnom opterecenju
I_sn = (Pn*10^(3)+P_meh)/(N_r*E_2*(1-sn)*cos_phi_2);    %nazivna struja stapa [A]
P_cu2 = N_r * I_sn^2 * (R_sto+R_pr);   %gubici u bakru kaveza [W]
P_dod = 0.005 * Pn*10^(3);                %dodatni gubici pod teretom [W]
P_g = P_fe + P_meh + P_cu1 + P_cu2 + P_dod;   %ukupni gubici motora pod opterecenjem nazivnom snagom [W]
P_1 = Pn*10^(3) + P_g;                   %snaga koju motor uzima iz mreze [W]
eta = (Pn*10^(3))/(P_1) * 100;           %korisnost motora [%]
sn_izracunato = (P_cu2)/(Pn*10^(3)+P_cu2+P_meh);  %izracunato nazivno klizanje
n_n = nsm*(1-sn_izracunato);             %izracunata nazivna brzina vrtnje [min^(-1)]

%% Parametri nadomjesne sheme na nazivnoj brzini

f_nadomjesna = 50;
s_nadomjesna = sn_izracunato;

R_statora = R_1t;                 %radni otpor statora [Ohm]
X_statora = 12.56*f_nadomjesna*p*q_s*(z_u1/a_1)^(2)*(big_lambda_u1 + big_lambda_g1 + big_lambda_z1);  %rasipna reaktancija statora [Ohm]
X_rotora = 6.3*f_nadomjesna*K_r*(big_lambda_u_k+big_lambda_pr+big_lambda_z2); %rasipna reaktancija rotora reducirana na statorsku stranu [Ohm]
T_nadomjesna = (h_1r*10^(-1))/(50) * sqrt(1*fn*s_nadomjesna*(kappa)/(K_t));
faktor_potiskivanja_nadomjesna = 1;
zeta_nadomjesna = 1;
R_sk_nadomjesna = (K_t)/(q_stapa*kappa) * (l_fe*faktor_potiskivanja_nadomjesna+l_0*10^(-3));
R_rotora = (1/s_nadomjesna)*K_r*(R_sk_nadomjesna + R_pr); %radni otpor rotora [Ohm]
E_0f = sqrt(((Un)/(sqrt(3))*faktor_snage_0 - I_0*R_statora)^2 + ((Un)/(sqrt(3)) * sind(fazni_pomak) - I_0*X_statora)^2);
R_0 = (3*E_0f^2)/P_fe;
X_m = E_0f/I_mi;

%% Izracun momentne karakteristike u 10 tocaka

s_arr = [1 0.8 0.6 0.4 0.2 0.1 0.05 0.02 0.01 0.005];  %klizanje u 10 tocaka
T_arr = [0 0 0 0 0 0 0 0 0 0];                         %brojna visina stapa u 10 tocaka

for i = 1:length(s_arr)
       T_arr(i) = (h_cur*10^(-1))/(50) * sqrt(s_arr(i)*fn*(b_cur)/(b_ur)*(kappa)/(K_t)); 
end %izracun brojnosti visine utora u rotoru u 10 tocaka

faktor_potiskivanja_arr = [2.5 2.3 2 1.6 1.15 1.1 1 1 1 1 ]; %ocitavanje faktora potiskivanja slika 9.6.
R_stapa_arr = [0 0 0 0 0 0 0 0 0 0];

for i = 1:length(s_arr)
    R_stapa_arr(i) = (K_t)/(q_stapa*kappa) * (l_fe*faktor_potiskivanja_arr(i)+l_0*10^(-3));
end %izracun otpora stapa rotora u 10 tocaka

R_rotora_arr = [0 0 0 0 0 0 0 0 0 0];

for i = 1:length(s_arr)
    R_rotora_arr(i) = K_r * (R_stapa_arr(i) + R_pr);
end %izracun otpora rotora u 10 tocaka

zeta_arr = [0.58 0.67 0.75 0.87 0.97 0.98 1 1 1 1]; %faktor korekcije ocitan sa slike 9.11.
lambda_u_k_arr = [0 0 0 0 0 0 0 0 0 0];

for i = 1:length(s_arr)
    lambda_u_k_arr(i) = l_fe*((h_cur*zeta_arr(i))/(3*b_ur)  + h_0r/b_0r) * 0.4 * pi *10^(-6);
end %izracun stvarne specificne vodljivosti utora rotora u 10 tocaka

X_r_arr = [0 0 0 0 0 0 0 0 0 0];

for i = 1:length(s_arr)
    X_r_arr(i) = 6.3*fn*K_r*(lambda_u_k_arr(i)+big_lambda_pr+big_lambda_z2);
end %izracun stvarne reaktancije rotora preracunate na statorsku stranu [Ohm]

M_arr = [0 0 0 0 0 0 0 0 0 0];

for i = 1:length(s_arr)
    M_arr(i) = (3*p*(Un/sqrt(3))^2*R_rotora_arr(i))/(s_arr(i)*2*pi*fn*((R_statora+R_rotora_arr(i)/s_arr(i))^2 + (X_statora+X_r_arr(i))^2));
end %izracun momenta u 10 koraka

n_arr = [0 0 0 0 0 0 0 0 0 0];

for i = 1:length(s_arr)
    n_arr(i) = 1500*(1-s_arr(i));
end

s_mali_koraci = 1:-0.0005:0;
M_mali_koraci = zeros(1,2001);
n_mali_koraci = zeros(1,2001);
T_mali_koraci = zeros(1,2001);
zeta_mali_koraci = zeros(1,2001);
R_stapa_mali_koraci = zeros(1,2001);
R_rotora_mali_koraci = zeros(1,2001);
lambda_mali_koraci = zeros(1,2001);
X_mali_koraci = zeros(1,2001);

for i = 1:length(M_mali_koraci)
    n_mali_koraci(i) = nsm*(1-s_mali_koraci(i));
end

for i = 1:length(M_mali_koraci)
    T_mali_koraci(i) = (h_cur*10^(-1))/(50) * sqrt(s_mali_koraci(i)*fn*(b_cur)/(b_ur)*(kappa)/(K_t));
end



faktor_potisk_mali_koraci = pchip(T_arr,faktor_potiskivanja_arr,T_mali_koraci);
zeta_mali_koraci = pchip(T_arr,zeta_arr,T_mali_koraci);
%M_mali_koraci = pchip(n_arr,M_arr,n_mali_koraci);

for i = 1:length(M_mali_koraci)
    R_stapa_mali_koraci(i) = (K_t)/(q_stapa*kappa) * (l_fe*faktor_potisk_mali_koraci(i)+l_0*10^(-3));
end 

for i = 1:length(M_mali_koraci)
    R_rotora_mali_koraci(i) = K_r * (R_stapa_mali_koraci(i) + R_pr);
end 

for i = 1:length(M_mali_koraci)
    lambda_mali_koraci(i) = l_fe*((h_cur*zeta_mali_koraci(i))/(3*b_ur)  + h_0r/b_0r) * 0.4 * pi *10^(-6);
end 

for i = 1:length(M_mali_koraci)
    X_mali_koraci(i) = 6.3*fn*K_r*(lambda_mali_koraci(i)+big_lambda_pr+big_lambda_z2);
end 

for i = 1:length(M_mali_koraci)
    M_mali_koraci(i) = (3*p*(Un/sqrt(3))^2*R_rotora_mali_koraci(i))/(s_mali_koraci(i)*2*pi*fn*((R_statora+R_rotora_mali_koraci(i)/s_mali_koraci(i))^2 + (X_statora+X_mali_koraci(i))^2));
end

plot (n_arr,M_arr);
grid on
figure 
plot(n_mali_koraci,M_mali_koraci,'LineWidth',1.5,'Color','blue');
xlabel("n, min^{-1}");
ylabel("M, Nm");
grid on
figure
plot(T_mali_koraci,zeta_mali_koraci);
grid on
figure
plot(T_mali_koraci,faktor_potisk_mali_koraci);
grid on

%% Proracun nazivne struje preko dobivenih parametara nadomjesne sheme


Z_uk = R_statora + X_statora*sqrt(-1) + ((R_0*sqrt(-1)*X_m)*(R_rotora+sqrt(-1)*X_rotora))/(R_0*sqrt(-1)*X_m + (R_0+sqrt(-1)*X_m)*(R_rotora+sqrt(-1)*X_rotora));
Z_uk_abs = abs(Z_uk);
cos_phi_n = real(Z_uk)/Z_uk_abs;
I_n = (Un/sqrt(3))/Z_uk_abs;

%% Proracun poteznog i maksimalnog momenta

M_k = M_arr(1);
% M_n = (Pn*10^3)/(n_n*pi/30);
% 
% n_arit_sredina = (1350+1425)/2;
% s_arit_sredina = (nsm-n_arit_sredina)/(nsm);
% 
% %vrijednosti visinske brojnosti stapa, otpora rotora i rasipne reaktancije
% %u pretpostavljenoj maksimalnoj frekvenciji
% 
% T_pretp = (h_cur*10^(-1))/(50) * sqrt(s_arit_sredina*fn*(b_cur)/(b_0r)*(kappa)/(K_t));
% faktor_potiskivanja_pretp = 1.2;
% R_stapa_pretp = (K_t)/(q_stapa*kappa) * (l_fe*faktor_potiskivanja_pretp+l_0*10^(-3));
% R_rotora_pretp = K_r * (R_stapa_pretp + R_pr);
% zeta_pretp = 0.97;
% lambda_pretp = l_fe*((h_1r*zeta_pretp)/(3*b_0r) * 0.95 + h_0r/b_0r) * 0.4 * pi *10^(-6);
% X_r_pretp = 6.3*fn*K_r*(lambda_pretp+big_lambda_pr+big_lambda_z2);
% 
% %proracun preciznijeg klizanja s_max
% 
% s_max = R_rotora_pretp/(sqrt(R_statora^2+(X_1+X_r_pretp)^2));
% M_max = (3*p*(Un/sqrt(3))^2*R_rotora_pretp)/(s_max*2*pi*fn*((R_statora+R_rotora_pretp/s_max)^2 + (X_statora+X_r_pretp)^2));

for i = 1755:length(M_mali_koraci)
    if M_mali_koraci(i) > M_mali_koraci(i+1)
        M_max = M_mali_koraci(i);
        break
    end
end   

%% Iscrtavanje ovisnosti struje o brzini motora

Z_stator =  R_statora + sqrt(-1)*X_statora;
%I_arr_prva_varijanta = zeros(1,10);
I_arr_druga_varijanta = zeros(1,10);
%E_inducirani = 0;
for i = 1 : length(M_arr)
    
    %I_arr_prva_varijanta(i) = 1/X_m * sqrt((M_arr(i) * nsm * pi * s_arr(i))/(R_rotora_arr(i)*3*30)) * sqrt((R_rotora_arr(i)/s_arr(i))^2 + (X_m+X_r_arr(i))^2);
    I_arr_druga_varijanta(i) = sqrt((M_arr(i) * nsm * pi * s_arr(i))/(R_rotora_arr(i)*3*30));

end

I_arr_mali_koraci = spline(n_arr,I_arr_druga_varijanta,n_mali_koraci);
%figure 
%plot(n_arr,I_arr_prva_varijanta);
%grid on
figure
plot(n_arr,I_arr_druga_varijanta);
grid on
figure 
plot(n_mali_koraci,I_arr_mali_koraci,'LineWidth',1.5,'Color','blue');
xlabel("n, min^{-1}");
ylabel("I, A");
ylim([0,700]);
grid on

