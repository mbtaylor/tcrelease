<?xml version="1.0"?>
<!-- 
 !  This is a mostly-straightforward stylesheet for transforming from
 !  XHTML to HTML - elements are basically copied as they are found,
 !  but since the xsl:output method is "html" the output is browser-friendly
 !  HTML rather than well-formed XML.
 !
 !  The clever bit is that for "img" elements, if their
 !  "src" attribute corresponds to a file that can be turned into a 
 !  javax.swing.ImageIcon, the "width" and "height" attributes will be
 !  filled in with the correct values.  
 !
 !  This uses XALAN's java XSLT extension mechanism.  XALAN is the 
 !  XSLT processor used by J2SE1.4; if XALAN is not what's doing the 
 !  parsing, or the img src does not correspond to an available image, 
 !  this functionality will just be absent.
 !-->

<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:java="http://xml.apache.org/xalan/java"
                xmlns:File="xalan://java.io.File"
                xmlns:ImageIcon="xalan://javax.swing.ImageIcon"
                xmlns:FileChecker="xalan://FileChecker"
                exclude-result-prefixes="java File ImageIcon FileChecker"
                >

  <xsl:param name="BASEDIR" select="'.'"/>

  <xsl:output method="html"
              doctype-public="-//W3C//DTD HTML 3.2//EN"/>

  <xsl:template match="*">
    <xsl:copy>
      <xsl:apply-templates select="*|@*|text()"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="@*">
    <xsl:copy/>
  </xsl:template>

  <xsl:template match="img">
    <xsl:element name="img">
      <xsl:apply-templates select="@*"/>
      <xsl:if test="function-available('ImageIcon:getIconWidth')">
        <xsl:variable name="src" select="string(./@src)"/>
        <xsl:variable name="srcFile" select="File:new($BASEDIR,$src)"/>
        <xsl:variable name="srcLoc" select="java:toString($srcFile)"/>
        <xsl:variable name="icon" select="ImageIcon:new($srcLoc)"/>
        <xsl:variable name="width" select="java:getIconWidth($icon)"/>
        <xsl:variable name="height" select="java:getIconHeight($icon)"/>
        <xsl:if test="$width&gt;=0">
          <xsl:attribute name="width">
            <xsl:value-of select="$width"/>
          </xsl:attribute>
        </xsl:if>
        <xsl:if test="$height&gt;=0">
          <xsl:attribute name="height">
            <xsl:value-of select="$height"/>
          </xsl:attribute>
        </xsl:if>
      </xsl:if>
    </xsl:element>
  </xsl:template>

  <xsl:template match="a">
    <xsl:element name="a">
      <xsl:apply-templates select="@name|@href|text()|*"/>
    </xsl:element>
    <xsl:if test="@reportfilesize">
      <xsl:if test="function-available('FileChecker:reportFileSize')">
        <xsl:text> (</xsl:text>
        <xsl:value-of select="FileChecker:reportFileSize(string(@href))"/>
        <xsl:text>)</xsl:text>
      </xsl:if>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
      
