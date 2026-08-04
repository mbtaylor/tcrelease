<?xml version="1.0"?>
<!DOCTYPE xsl:stylesheet [
  <!ENTITY cr "&#xa;">
]>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

  <xsl:output method="text" media-type="text/latex"/>
  <xsl:strip-space elements="*"/>

  <!-- Top level element -->

  <xsl:template match="sun">
    <xsl:text>
      \documentclass{article}
      \begin{document}
    </xsl:text>
    <xsl:apply-templates mode="title"/>
    <xsl:apply-templates select="docbody/sect"/>
    <xsl:text>\end{document}&cr;</xsl:text>
  </xsl:template>


  <!-- Normal processing -->

  <xsl:template match="sect/subhead/title">
    <xsl:text>\section{</xsl:text>
    <xsl:apply-templates/>
    <xsl:text>}
    </xsl:text>
    <xsl:if test="../../@id">
      <xsl:text>\ref{</xsl:text>
      <xsl:value-of select="@id"/>
      <xsl:text>}&cr;</xsl:text>
    </xsl:if>
  </xsl:template>

  <xsl:template match="p|px">
    <xsl:apply-templates/>
    <xsl:text>&cr;</xsl:text>
  </xsl:template>

  <xsl:template match="ul">
    <xsl:call-template name="environment">
      <xsl:with-param name="env" select="'itemize'"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="ol">
    <xsl:call-template name="environment">
      <xsl:with-param name="env" select="'enumerate'"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="dl">
    <xsl:call-template name="environment">
      <xsl:with-param name="env" select="'description'"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="verbatim">
    <xsl:call-template name="environment">
      <xsl:with-param name="env" select="'verbatim'"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="li">
    <xsl:text>\item </xsl:text>
    <xsl:apply-templates/>
    <xsl:text>&cr;</xsl:text>
  </xsl:template>

  <xsl:template match="dt">
    <xsl:text>\item[</xsl:text>
    <xsl:apply-templates/>
    <xsl:text>] </xsl:text>
  </xsl:template>

  <xsl:template match="dd">
    <xsl:apply-templates/>
  </xsl:template>
    
  <xsl:template match="strong">
    <xsl:call-template name="commandarg">
      <xsl:with-param name='command' select="'textbf'"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="em">
    <xsl:call-template name="commandarg">
      <xsl:with-param name='command' select="'textem'"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template match="code">
    <xsl:call-template name="commandarg">
      <xsl:with-param name="command" select="'texttt'"/>
    </xsl:call-template>
  </xsl:template>


  <!-- Title page -->

  <xsl:template mode="title" match="docinfo/title">
    <xsl:text>\newcommand{\stardoctitle}{</xsl:text>
    <xsl:apply-templates mode="title"/>
    <xsl:text>}&cr;</xsl:text>
  </xsl:template>

  <xsl:template mode="title" match="docbody">
    <xsl:text>\newcommand{\stardocabstract}{&cr;</xsl:text>
    <xsl:apply-templates select="abstract"/>
    <xsl:text>}&cr;</xsl:text>
  </xsl:template>

  <xsl:template mode="title" match="authorlist">
    <xsl:text>\newcommand{\stardocauthors}{</xsl:text>
    <xsl:apply-templates mode="title"/>
    <xsl:text>}&cr;</xsl:text>
  </xsl:template>

  <xsl:template mode="title" match="author">
    <xsl:apply-templates mode="title"/>
    <xsl:if test="following::author">
      <xsl:text>, </xsl:text>
    </xsl:if>
  </xsl:template>


  <!-- subroutines -->

  <xsl:template name="environment">
    <xsl:value-of select="concat('\begin{', $env, '}&cr;')"/>
    <xsl:apply-templates/>
    <xsl:value-of select="concat('\end{', $env, '}&cr;')"/>
  </xsl:template>

  <xsl:template name="commandarg">
    <xsl:value-of select="concat('\', $command, '{')"/>
    <xsl:apply-templates/>
    <xsl:value-of select="'}&cr;'"/>
  </xsl:template>

</xsl:stylesheet>
