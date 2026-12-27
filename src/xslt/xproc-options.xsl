<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:p="http://www.w3.org/ns/xproc"
 xmlns:xmeta="https://www.daliboris.cz/ns/xproc/meta/1.0"
 xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
 exclude-result-prefixes="#all"
 version="3.0">
 <xd:doc scope="stylesheet" xml:lang="en">
  <xd:desc>
   <xd:p>Functions that read the declarations of options (p:option) of XProc pipelines. A module to include or import.</xd:p>
  </xd:desc>
 </xd:doc>
 <xd:doc scope="stylesheet" xml:lang="cs">
  <xd:desc>
   <xd:p>Funkce, které čtou deklarace voleb (p:option) pipeline XProc. Modul k vložení nebo importu.</xd:p>
  </xd:desc>
 </xd:doc>

 <xd:doc xml:lang="en">
  <xd:desc>Options declared by a pipeline (p:declare-step as the root element; options of nested steps are left out).</xd:desc>
  <xd:param name="pipeline">Absolute URI of the pipeline.</xd:param>
  <xd:return>The declarations in document order. A missing file is the error FODC0002.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc>Volby deklarované pipeline (kořenový prvek p:declare-step; volby vnořených kroků se vynechají).</xd:desc>
  <xd:param name="pipeline">Absolutní URI pipeline.</xd:param>
  <xd:return>Deklarace v pořadí dokumentu. Chybějící soubor je chyba FODC0002.</xd:return>
 </xd:doc>
 <xsl:function name="xmeta:options" as="element(p:option)*">
  <xsl:param name="pipeline" as="xs:string"/>
  <xsl:sequence select="doc($pipeline)/p:declare-step/p:option"/>
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc>Strings allowed for an option: the literals of @values, without @values those of the default in @select.</xd:desc>
  <xd:param name="option">The declaration (may be empty).</xd:param>
  <xd:return>The strings; empty if there are no literals.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc>Řetězce povolené pro volbu: literály z @values, bez @values literály výchozí hodnoty v @select.</xd:desc>
  <xd:param name="option">Deklarace (může chybět).</xd:param>
  <xd:return>Řetězce; prázdné, pokud žádné literály nejsou.</xd:return>
 </xd:doc>
 <xsl:function name="xmeta:option-values" as="xs:string*">
  <xsl:param name="option" as="element(p:option)?"/>
  <xsl:sequence select="($option/@values, $option/@select)[1] => xmeta:string-literals()"/>
 </xsl:function>

 <xd:doc xml:lang="en">
  <xd:desc>Reads the string literals of an XPath expression, e.g. <xd:i>('A', 'B')</xd:i>. The expression is not evaluated.</xd:desc>
  <xd:param name="expression">The expression (may be empty).</xd:param>
  <xd:return>The strings without quotes.</xd:return>
 </xd:doc>
 <xd:doc xml:lang="cs">
  <xd:desc>Přečte řetězcové literály výrazu XPath, např. <xd:i>('A', 'B')</xd:i>. Výraz se nevyhodnocuje.</xd:desc>
  <xd:param name="expression">Výraz (může chybět).</xd:param>
  <xd:return>Řetězce bez uvozovek.</xd:return>
 </xd:doc>
 <xsl:function name="xmeta:string-literals" as="xs:string*">
  <xsl:param name="expression" as="xs:string?"/>
  <xsl:analyze-string select="string($expression)" regex="'((?:[^']|'')*)'|&quot;((?:[^&quot;]|&quot;&quot;)*)&quot;">
   <xsl:matching-substring>
    <xsl:sequence select="if (regex-group(1)) then replace(regex-group(1), '''''', '''') else replace(regex-group(2), '&quot;&quot;', '&quot;')"/>
   </xsl:matching-substring>
  </xsl:analyze-string>
 </xsl:function>

</xsl:stylesheet>
