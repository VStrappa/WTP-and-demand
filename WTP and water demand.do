
*==============================================================
* CONTINGENT VALUATION MODEL: DOUBLE-BOUNDED DICHOTOMOUS CHOICE
*==============================================================
{
doubleb bid1 bid2 pregunta1 pregunta2 deficit area genero edu_superior citricos palto uvas hortalizas trabajoagro subte comprar_agua conspozo percep_proyecto [pweight=weight]

*==============================================================
* MEAN WILLINGNESS TO PAY (WTP)
*==============================================================

*--------------------------------------------------------------
* 1. Compute weighted means for explanatory variables
*--------------------------------------------------------------
foreach v in deficit area genero edu_superior citricos palto uvas hortalizas trabajoagro subte comprar_agua conspozo percep_proyecto {
    quietly summarize `v' [aw=weight], meanonly
    scalar m_`v' = r(mean)
}

*--------------------------------------------------------------
* 2. Compute WTP evaluated at weighted means
*--------------------------------------------------------------
nlcom (WTP_mean: _b[_cons] + m_deficit*_b[deficit] + m_area*_b[area] + m_genero*_b[genero] + m_edu_superior*_b[edu_superior] + m_citricos*_b[citricos] + m_palto*_b[palto] + m_uvas*_b[uvas] + m_hortalizas*_b[hortalizas] + m_trabajoagro*_b[trabajoagro] + m_subte*_b[subte] + m_comprar_agua*_b[comprar_agua] + m_conspozo*_b[conspozo]+m_percep_proyecto*_b[percep_proyecto]) 

}
*==============================================================
* ROBUSTNESS ANALYSIS
*==============================================================

*--------------------------------------------------------------
* 1. No controls
*--------------------------------------------------------------
*doubleb bid1 bid2 pregunta1 pregunta2 deficit [pweight=weight]
*nlcom (WTP_mean: _b[_cons] + m_deficit*_b[deficit]) 

*--------------------------------------------------------------
* 2. Sociodemographic controls
*--------------------------------------------------------------
*doubleb bid1 bid2 pregunta1 pregunta2 deficit genero edu_superior [pweight=weight]
*nlcom (WTP_mean: _b[_cons] + m_deficit*_b[deficit] + m_genero*_b[genero] + m_edu_superior*_b[edu_superior]) 

*--------------------------------------------------------------
* 3. Water use variables
*--------------------------------------------------------------
*doubleb bid1 bid2 pregunta1 pregunta2 deficit subte comprar_agua conspozo [pweight=weight]
*nlcom (WTP_mean: _b[_cons] + m_deficit*_b[deficit] + m_subte*_b[subte] + m_comprar_agua*_b[comprar_agua] + m_conspozo*_b[conspozo]) 

*--------------------------------------------------------------
* 4. Agronomic variables
*--------------------------------------------------------------
*doubleb bid1 bid2 pregunta1 pregunta2 deficit citricos palto uvas hortalizas trabajoagro [pweight=weight]
*nlcom (WTP_mean: _b[_cons] + m_deficit*_b[deficit] + m_citricos*_b[citricos] + m_palto*_b[palto] + m_uvas*_b[uvas] + m_hortalizas*_b[hortalizas] + m_trabajoagro*_b[trabajoagro]) 

*==============================================================
* WATER DEMAND
*==============================================================

xtset nid
*--------------------------------------------------------------
*Panel, only positive
*--------------------------------------------------------------
xtreg vol c.bid area trabajoagro i.genero i.edu_superior i.deficit i.citricos i.palto i.uvas i.hortalizas i.comprar_agua  i.subte i.conspozo i.percep_proyecto if pregunta==1, re vce(cluster nid)
eststo panel_positive
margins, dydx(bid)
*--------------------------------------------------------------
*Panel, all
*--------------------------------------------------------------
xtreg vol c.bid area trabajoagro i.genero i.edu_superior i.deficit i.citricos i.palto i.uvas i.hortalizas i.comprar_agua  i.subte i.conspozo i.percep_proyecto, re vce(cluster nid)
eststo panel_all
margins, dydx(bid)
*--------------------------------------------------------------
*Tobit panel, all
*--------------------------------------------------------------
xttobit vol c.bid area trabajoagro i.genero i.edu_superior i.deficit i.citricos i.palto i.uvas i.hortalizas i.comprar_agua  i.subte i.conspozo i.percep_proyecto, ll(0) vce(bootstrap)
eststo ptobit_lin
margins, dydx(bid)
*--------------------------------------------------------------
*Tobit panel, all and quadratic
*--------------------------------------------------------------
xttobit vol c.bid##c.bid area trabajoagro i.genero i.edu_superior i.deficit i.citricos i.palto i.uvas i.hortalizas i.comprar_agua  i.subte i.conspozo i.percep_proyecto, ll(0) vce(bootstrap)
eststo ptobit_quad
margins, dydx(bid)
testparm c.bid##c.bid
