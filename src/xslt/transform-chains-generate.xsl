<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:p="http://www.w3.org/ns/xproc"
 xmlns:f="https://www.daliboris.cz/ns/xslt/functions/transform-chains"
 xmlns:xmeta="https://www.daliboris.cz/ns/xproc/meta/1.0"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 exclude-result-prefixes="xs f xmeta xd"
 version="3.0">
 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p>Generates a library with the steps {step}-chain from an XProc step library.</xd:p>
   <xd:p>A chain is generated for every step with p:choose, whose p:when[@test = '$debug'] holds the single p:xslt steps and whose p:otherwise calls {step}-chain.
    The generated step runs the same stylesheets in the same order through transform-chain.xsl.</xd:p>
   <xd:p>Stylesheets that process parts of the document independently can run on more parts at the same time: xmeta:split on the first of them and xmeta:merge on the last
    one hold the @href of the stylesheets that split the document and join it again. The generated step then has the option parts (default 1: the document is not split).</xd:p>
   <xd:p>Anything in p:when that a chain cannot express ends the transformation with an error.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p>Z knihovny kroků XProc vygeneruje knihovnu s kroky {krok}-chain.</xd:p>
   <xd:p>Řetězec vznikne pro každý krok s p:choose, jehož p:when[@test = '$debug'] obsahuje jednotlivé kroky p:xslt a jehož p:otherwise volá {krok}-chain.
    Vygenerovaný krok spustí tytéž šablony ve stejném pořadí pomocí transform-chain.xsl.</xd:p>
   <xd:p>Šablony, které zpracovávají části dokumentu nezávisle, mohou běžet nad více částmi současně: xmeta:split na první z nich a xmeta:merge na poslední
    obsahují @href šablon, které dokument rozdělí a zase spojí. Vygenerovaný krok pak má volbu parts (výchozí 1: dokument se nedělí).</xd:p>
   <xd:p>Vše, co v p:when nelze řetězcem vyjádřit, ukončí transformaci chybou.</xd:p>
  </xd:desc>
 </xd:doc>

 <xsl:output method="xml" indent="yes"/>
 <xsl:mode on-no-match="fail" name="step"/>

 <xd:doc xml:lang="en"><xd:desc>URI of transform-chain.xsl relative to the library.</xd:desc></xd:doc>
 <xd:doc xml:lang="cs"><xd:desc>URI šablony transform-chain.xsl relativní ke knihovně.</xd:desc></xd:doc>
 <xsl:param name="chain-stylesheet-href" as="xs:string" required="yes"/>

 <xd:doc xml:lang="en"><xd:desc>The generated library.</xd:desc></xd:doc>
 <xd:doc xml:lang="cs"><xd:desc>Vygenerovaná knihovna.</xd:desc></xd:doc>
 <xsl:template match="/">
  <xsl:variable name="steps" select="//p:declare-step[p:choose/p:otherwise/*[name() = ancestor::p:declare-step[1]/@type || '-chain']]"/>
  <xsl:if test="empty($steps)">
   <xsl:sequence select="f:error(/*, 'no step calls its chain in p:otherwise')"/>
  </xsl:if>
  <p:library version="3.0">
   <xsl:for-each select="distinct-values($steps/@type ! substring-before(., ':'))">
    <xsl:namespace name="{.}" select="namespace-uri-for-prefix(., $steps[1])"/>
   </xsl:for-each>
   <xsl:if test="$steps//p:xslt/@xmeta:split">
    <!-- for the type of the option parts -->
    <xsl:namespace name="xs" select="'http://www.w3.org/2001/XMLSchema'"/>
   </xsl:if>
   <xsl:comment select="' Generated from ' || tokenize(base-uri(/), '/')[last()] || ' by transform-chains-generate.xsl; do not edit. '"/>
   <xsl:apply-templates select="$steps"/>
  </p:library>
 </xsl:template>

 <xd:doc xml:lang="en"><xd:desc>A step with the chain.</xd:desc></xd:doc>
 <xd:doc xml:lang="cs"><xd:desc>Krok s řetězcem.</xd:desc></xd:doc>
 <xsl:template match="p:declare-step">
  <xsl:variable name="chain" select="p:choose[p:otherwise/*[name() = current()/@type || '-chain']]"/>
  <xsl:if test="count($chain) ne 1 or count($chain/p:when) ne 1 or $chain/p:when/@test ne '$debug'">
   <xsl:sequence select="f:error(., 'expected one p:choose with one p:when test=&quot;$debug&quot;')"/>
  </xsl:if>
  <xsl:variable name="stylesheets" as="element(p:xslt)*">
   <xsl:apply-templates select="$chain/p:when/*" mode="step"/>
  </xsl:variable>
  <!-- the serialization properties of the last stylesheet belong to the result, transform() would lose its character map -->
  <xsl:variable name="last" select="$stylesheets[last()][f:has-character-map(resolve-uri(@href, base-uri($chain)))]"/>
  <xsl:variable name="chained" select="$stylesheets except $last"/>
  <!-- positions of the first and the last stylesheet that run on the parts -->
  <xsl:variable name="split" select="index-of($stylesheets ! exists(@split), true())"/>
  <xsl:variable name="merge" select="index-of($stylesheets ! exists(@merge), true())"/>
  <xsl:if test="exists(($split, $merge)) and not(count($split) eq 1 and count($merge) eq 1 and $split le $merge and $merge le count($chained))">
   <xsl:sequence select="f:error(., 'expected one xmeta:split and one xmeta:merge, on the same or a later stylesheet of the chain')"/>
  </xsl:if>
  <p:declare-step type="{@type}-chain">
   <p:input port="source" primary="true" sequence="true"/>
   <p:output port="result" primary="true" sequence="true"/>
   <xsl:comment> stylesheets to run before and after the chain, in the same transformation </xsl:comment>
   <p:option name="preceding" as="map(*)*" select="()"/>
   <xsl:if test="empty($last)">
    <p:option name="following" as="map(*)*" select="()"/>
   </xsl:if>
   <xsl:if test="exists($split)">
    <xsl:comment> number of parts processed at the same time, if the processor can do it; 1 = the document is not split </xsl:comment>
    <p:option name="parts" as="xs:integer" select="1"/>
   </xsl:if>
   <!-- a variable for each stylesheet: the list stays readable, also in diffs -->
   <xsl:for-each select="$chained">
    <p:variable name="s{format-integer(position(), '00')}" as="map(*)"
     select="map {{'href' : resolve-uri('{@href}', static-base-uri()){@parameters ! (', ''parameters'' : ' || .)}}}"/>
   </xsl:for-each>
   <xsl:variable name="names" select="(1 to count($chained)) ! ('$s' || format-integer(., '00'))"/>
   <xsl:variable name="following" select="'$following'[empty($last)]"/>
   <xsl:choose>
    <xsl:when test="empty($split)">
     <xsl:sequence select="f:chain(('$preceding', $names, $following))"/>
    </xsl:when>
    <xsl:otherwise>
     <p:choose>
      <p:when test="$parts gt 1">
       <xsl:sequence select="f:chain(('$preceding', $names[position() lt $split]))"/>
       <p:xslt>
        <p:with-input port="stylesheet" href="{$stylesheets/@split}"/>
        <p:with-option name="parameters" select="map {{'parts' : $parts}}"/>
       </p:xslt>
       <p:for-each>
        <p:with-input select="/*/*"/>
        <xsl:sequence select="f:chain($names[position() = $split to $merge])"/>
       </p:for-each>
       <p:wrap-sequence wrapper="parts"/>
       <p:xslt>
        <p:with-input port="stylesheet" href="{$stylesheets/@merge}"/>
       </p:xslt>
       <xsl:sequence select="f:chain(($names[position() gt $merge], $following))[exists(($names[position() gt $merge], $following))]"/>
      </p:when>
      <p:otherwise>
       <xsl:sequence select="f:chain(('$preceding', $names, $following))"/>
      </p:otherwise>
     </p:choose>
    </xsl:otherwise>
   </xsl:choose>
   <xsl:for-each select="$last">
    <p:xslt>
     <p:with-input port="stylesheet" href="{@href}"/>
     <xsl:if test="@parameters">
      <p:with-option name="parameters" select="{@parameters}"/>
     </xsl:if>
    </p:xslt>
   </xsl:for-each>
  </p:declare-step>
 </xsl:template>

 <xd:doc xml:lang="en"><xd:desc>Steps switched off, debug dumps and documentation are not a part of the chain.</xd:desc></xd:doc>
 <xd:doc xml:lang="cs"><xd:desc>Vypnuté kroky, ladicí výpisy a dokumentace do řetězce nepatří.</xd:desc></xd:doc>
 <xsl:template mode="step" priority="2" match="p:*[@use-when = 'false()'] | *[@p:use-when = 'false()'] | *[local-name() = 'store'] 
  | p:if[@test = '$debug'][every $child in * satisfies local-name($child) = 'store'] | p:identity[not(*)] | p:documentation"/>

 <xd:doc xml:lang="en"><xd:desc>One stylesheet of the chain.</xd:desc></xd:doc>
 <xd:doc xml:lang="cs"><xd:desc>Jedna šablona řetězce.</xd:desc></xd:doc>
 <xsl:template mode="step" match="p:xslt">
  <xsl:variable name="stylesheet" select="p:with-input[@port = 'stylesheet']"/>
  <xsl:variable name="parameters" select="p:with-option[@name = 'parameters']"/>
  <xsl:choose>
   <xsl:when test="@* except (@name, @message, @xmeta:split, @xmeta:merge) or * except ($stylesheet, $parameters) or $stylesheet/(* | @* except (@port, @href)) or $parameters/(* | @* except (@name, @select))">
    <xsl:sequence select="f:error(., 'only p:with-input port=&quot;stylesheet&quot; with @href and p:with-option name=&quot;parameters&quot; with @select are supported')"/>
   </xsl:when>
   <xsl:when test="count($stylesheet/@href) ne 1 or matches($stylesheet/@href, '[{}'']')">
    <xsl:sequence select="f:error(., 'the stylesheet must have a constant @href')"/>
   </xsl:when>
   <xsl:when test="(@xmeta:split, @xmeta:merge) ! matches(., '[{}'']') = true()">
    <xsl:sequence select="f:error(., 'xmeta:split and xmeta:merge must be constant')"/>
   </xsl:when>
   <xsl:when test="contains($parameters/@select, '$')">
    <xsl:sequence select="f:error(., 'variables in the parameters are not available in the chain')"/>
   </xsl:when>
  </xsl:choose>
  <p:xslt href="{$stylesheet/@href}">
   <xsl:if test="$parameters">
    <xsl:attribute name="parameters" select="$parameters/@select"/>
   </xsl:if>
   <xsl:for-each select="@xmeta:split, @xmeta:merge">
    <xsl:attribute name="{local-name()}" select="."/>
   </xsl:for-each>
  </p:xslt>
 </xsl:template>

 <xd:doc xml:lang="en"><xd:desc>A call of another step of the same library: its stylesheets become a part of the chain. If the step has a chain of its own, the single steps are taken from its p:when.</xd:desc></xd:doc>
 <xd:doc xml:lang="cs"><xd:desc>Volání jiného kroku téže knihovny: jeho šablony se stanou součástí řetězce. Má-li krok vlastní řetězec, vezmou se jednotlivé kroky z jeho p:when.</xd:desc></xd:doc>
 <xsl:template mode="step" match="*[node-name() = root()/*/p:declare-step/resolve-QName(@type, .)][not(*)]">
  <xsl:variable name="step" select="root()/*/p:declare-step[resolve-QName(@type, .) = node-name(current())]"/>
  <xsl:variable name="chain" select="$step/p:choose[p:otherwise/*[name() = $step/@type || '-chain']]"/>
  <!-- values of options and variables cannot get into the chain: p:xslt with a variable is an error -->
  <xsl:apply-templates select="if ($chain) then $chain/p:when/* else $step/(* except (p:input, p:output, p:option, p:variable))" mode="step"/>
 </xsl:template>

 <xd:doc xml:lang="en"><xd:desc>Anything else cannot be a part of the chain.</xd:desc></xd:doc>
 <xd:doc xml:lang="cs"><xd:desc>Cokoli jiného nemůže být součástí řetězce.</xd:desc></xd:doc>
 <xsl:template mode="step" match="*" priority="-1">
  <xsl:sequence select="f:error(., 'a chain cannot contain this step')"/>
 </xsl:template>

 <xd:doc xml:lang="en">
  <xd:desc>The step that runs stylesheets in one transformation.</xd:desc>
  <xd:param name="variables">Names of the variables and options with the stylesheets, with the dollar sign.</xd:param>
  <xd:return>The step p:xslt with transform-chain.xsl.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc>Krok, který spustí šablony v jedné transformaci.</xd:desc>
  <xd:param name="variables">Jména proměnných a voleb se šablonami, včetně znaku dolaru.</xd:param>
  <xd:return>Krok p:xslt se šablonou transform-chain.xsl.</xd:return>
 </xd:doc>
 <xsl:function name="f:chain" as="element(p:xslt)">
  <xsl:param name="variables" as="xs:string*"/>
  <p:xslt>
   <p:with-input port="stylesheet" href="{$chain-stylesheet-href}"/>
   <p:with-option name="parameters" select="map {{'stylesheets' : ({string-join($variables, ', ')})}}"/>
  </p:xslt>
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc>Tells whether a stylesheet or a module that it includes or imports uses a character map in the output.</xd:desc>
  <xd:param name="href">Absolute URI of the stylesheet.</xd:param>
  <xd:return>True if it uses one.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc>Zjistí, zda šablona nebo modul, který vkládá či importuje, používá ve výstupu mapu znaků.</xd:desc>
  <xd:param name="href">Absolutní URI šablony.</xd:param>
  <xd:return>True, pokud ji používá.</xd:return>
 </xd:doc>
 <xsl:function name="f:has-character-map" as="xs:boolean">
  <xsl:param name="href" as="xs:anyURI"/>
  <xsl:variable name="stylesheet" select="doc($href)/*"/>
  <xsl:sequence select="exists($stylesheet/xsl:output/@use-character-maps)
   or (some $module in $stylesheet/(xsl:import | xsl:include) satisfies f:has-character-map(resolve-uri($module/@href, base-uri($module))))"/>
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc>Ends the transformation and names the place.</xd:desc>
  <xd:param name="node">Element that cannot be processed.</xd:param>
  <xd:param name="message">What is wrong.</xd:param>
  <xd:return>Never returns.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc>Ukončí transformaci a uvede místo.</xd:desc>
  <xd:param name="node">Prvek, který nelze zpracovat.</xd:param>
  <xd:param name="message">Co je špatně.</xd:param>
  <xd:return>Nikdy nevrací hodnotu.</xd:return>
 </xd:doc>
 <xsl:function name="f:error" as="item()*">
  <xsl:param name="node" as="element()"/>
  <xsl:param name="message" as="xs:string"/>
  <xsl:sequence select="error(QName('https://www.daliboris.cz/ns/xslt/functions/transform-chains', 'f:unsupported'),
   $node/ancestor-or-self::p:declare-step[1]/@type || ': ' || name($node) || ' ' || string-join($node/p:with-input/@href, ' ') || ': ' || $message)"/>
 </xsl:function>

</xsl:stylesheet>
