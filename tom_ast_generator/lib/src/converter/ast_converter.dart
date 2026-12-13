// AST Converter: Converts from Dart analyzer AST to serializable AST
// ignore_for_file: implementation_imports
// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:analyzer/dart/ast/ast.dart' as analyzer;
import 'package:analyzer/dart/ast/token.dart' as analyzer show Token, TokenType;

import 'package:tom_ast_model/src/ast/ast_core.dart';

/// Converts Dart analyzer AST nodes to serializable AST nodes
class AstConverter {
  /// Convert a compilation unit
  SCompilationUnit convertCompilationUnit(analyzer.CompilationUnit unit) {
    final directives = <SDirective>[];
    final declarations = <SCompilationUnitMember>[];
    final comments = <SComment>[];

    // Convert directives
    for (final directive in unit.directives) {
      final converted = convert(directive);
      _rejectUnknown(converted, directive);
      if (converted != null) {
        directives.add(converted as SDirective);
      }
    }

    // Convert declarations
    //
    // The unit's own two loops cast directly rather than through `_as`, so an
    // unhandled top-level form (`class B = A with M;` was the one the census
    // found) failed here as a bare `_SUnknownNode is not SDeclaration` cast
    // error. They get the same rejection as every other path.
    for (final declaration in unit.declarations) {
      final converted = convert(declaration);
      _rejectUnknown(converted, declaration);
      if (converted != null) {
        declarations.add(converted as SCompilationUnitMember);
      }
    }

    final compilationUnit = SCompilationUnit(
      offset: unit.offset,
      length: unit.length,
      scriptTag: unit.scriptTag?.scriptTag.lexeme,
      directives: directives,
      declarations: declarations,
      comments: comments,
    );

    // S2 step c (perf plan_3 §9.2): run the static lexical resolver so depth-0
    // local-variable uses carry their (depth, slot) coordinates on the node and
    // serialize into the bundle — the analyzer-free Flutter precompute target.
    // Idempotent: re-running recomputes identical coordinates.
    StaticResolver().resolve(declarations);

    return compilationUnit;
  }

  /// Main dispatch method to convert any AST node
  SAstNode? convert(analyzer.AstNode? node) {
    if (node == null) return null;

    // Declarations
    if (node is analyzer.FunctionDeclaration)
      return _convertFunctionDeclaration(node);
    if (node is analyzer.MethodDeclaration)
      return _convertMethodDeclaration(node);
    if (node is analyzer.ClassDeclaration)
      return _convertClassDeclaration(node);
    if (node is analyzer.MixinDeclaration)
      return _convertMixinDeclaration(node);
    if (node is analyzer.EnumDeclaration) return _convertEnumDeclaration(node);
    if (node is analyzer.ExtensionDeclaration)
      return _convertExtensionDeclaration(node);
    if (node is analyzer.VariableDeclaration)
      return _convertVariableDeclaration(node);
    if (node is analyzer.VariableDeclarationList)
      return _convertVariableDeclarationList(node);
    if (node is analyzer.FieldDeclaration)
      return _convertFieldDeclaration(node);
    if (node is analyzer.ConstructorDeclaration)
      return _convertConstructorDeclaration(node);
    if (node is analyzer.TopLevelVariableDeclaration)
      return _convertTopLevelVariableDeclaration(node);
    if (node is analyzer.FunctionTypeAlias)
      return _convertFunctionTypeAlias(node);
    if (node is analyzer.GenericTypeAlias)
      return _convertGenericTypeAlias(node);
    if (node is analyzer.EnumConstantDeclaration)
      return _convertEnumConstantDeclaration(node);

    // Statements
    if (node is analyzer.Block) return _convertBlock(node);
    if (node is analyzer.FunctionDeclarationStatement)
      return _convertFunctionDeclarationStatement(node);
    if (node is analyzer.VariableDeclarationStatement)
      return _convertVariableDeclarationStatement(node);
    if (node is analyzer.ExpressionStatement)
      return _convertExpressionStatement(node);
    if (node is analyzer.ReturnStatement) return _convertReturnStatement(node);
    if (node is analyzer.IfStatement) return _convertIfStatement(node);
    if (node is analyzer.ForStatement) return _convertForStatement(node);
    if (node is analyzer.WhileStatement) return _convertWhileStatement(node);
    if (node is analyzer.DoStatement) return _convertDoStatement(node);
    if (node is analyzer.SwitchStatement) return _convertSwitchStatement(node);
    if (node is analyzer.TryStatement) return _convertTryStatement(node);
    if (node is analyzer.BreakStatement) return _convertBreakStatement(node);
    if (node is analyzer.ContinueStatement)
      return _convertContinueStatement(node);
    if (node is analyzer.AssertStatement) return _convertAssertStatement(node);
    if (node is analyzer.YieldStatement) return _convertYieldStatement(node);
    if (node is analyzer.LabeledStatement)
      return _convertLabeledStatement(node);
    if (node is analyzer.EmptyStatement) return _convertEmptyStatement(node);

    // Expressions
    if (node is analyzer.SimpleIdentifier)
      return _convertSimpleIdentifier(node);
    if (node is analyzer.PrefixedIdentifier)
      return _convertPrefixedIdentifier(node);
    if (node is analyzer.BinaryExpression)
      return _convertBinaryExpression(node);
    if (node is analyzer.PrefixExpression)
      return _convertPrefixExpression(node);
    if (node is analyzer.PostfixExpression)
      return _convertPostfixExpression(node);
    if (node is analyzer.ConditionalExpression)
      return _convertConditionalExpression(node);
    if (node is analyzer.AssignmentExpression)
      return _convertAssignmentExpression(node);
    if (node is analyzer.MethodInvocation)
      return _convertMethodInvocation(node);
    if (node is analyzer.FunctionExpressionInvocation)
      return _convertFunctionExpressionInvocation(node);
    if (node is analyzer.IndexExpression) return _convertIndexExpression(node);
    if (node is analyzer.PropertyAccess) return _convertPropertyAccess(node);
    if (node is analyzer.ParenthesizedExpression)
      return _convertParenthesizedExpression(node);
    if (node is analyzer.FunctionExpression)
      return _convertFunctionExpression(node);
    if (node is analyzer.InstanceCreationExpression)
      return _convertInstanceCreationExpression(node);
    if (node is analyzer.ThisExpression) return _convertThisExpression(node);
    if (node is analyzer.SuperExpression) return _convertSuperExpression(node);
    if (node is analyzer.ThrowExpression) return _convertThrowExpression(node);
    if (node is analyzer.AwaitExpression) return _convertAwaitExpression(node);
    if (node is analyzer.AsExpression) return _convertAsExpression(node);
    if (node is analyzer.IsExpression) return _convertIsExpression(node);
    if (node is analyzer.CascadeExpression)
      return _convertCascadeExpression(node);
    if (node is analyzer.RethrowExpression)
      return _convertRethrowExpression(node);
    if (node is analyzer.NamedArgument) return _convertNamedArgument(node);
    if (node is analyzer.RecordLiteralNamedField)
      return _convertRecordLiteralNamedField(node);
    if (node is analyzer.SpreadElement) return _convertSpreadElement(node);
    if (node is analyzer.NullAwareElement)
      return _convertNullAwareElement(node);
    if (node is analyzer.IfElement) return _convertIfElement(node);
    if (node is analyzer.ForElement) return _convertForElement(node);

    // Literals
    if (node is analyzer.IntegerLiteral) return _convertIntegerLiteral(node);
    if (node is analyzer.DoubleLiteral) return _convertDoubleLiteral(node);
    if (node is analyzer.BooleanLiteral) return _convertBooleanLiteral(node);
    if (node is analyzer.SimpleStringLiteral)
      return _convertSimpleStringLiteral(node);
    if (node is analyzer.StringInterpolation)
      return _convertStringInterpolation(node);
    if (node is analyzer.AdjacentStrings) return _convertAdjacentStrings(node);
    if (node is analyzer.NullLiteral) return _convertNullLiteral(node);
    if (node is analyzer.ListLiteral) return _convertListLiteral(node);
    if (node is analyzer.SetOrMapLiteral) return _convertSetOrMapLiteral(node);
    if (node is analyzer.MapLiteralEntry) return _convertMapLiteralEntry(node);
    if (node is analyzer.SymbolLiteral) return _convertSymbolLiteral(node);
    if (node is analyzer.RecordLiteral) return _convertRecordLiteral(node);

    // Types
    if (node is analyzer.NamedType) return _convertNamedType(node);
    if (node is analyzer.GenericFunctionType)
      return _convertGenericFunctionType(node);
    if (node is analyzer.TypeArgumentList)
      return _convertTypeArgumentList(node);
    if (node is analyzer.TypeParameterList)
      return _convertTypeParameterList(node);
    if (node is analyzer.TypeParameter) return _convertTypeParameter(node);
    if (node is analyzer.RecordTypeAnnotation)
      return _convertRecordTypeAnnotation(node);
    if (node is analyzer.RecordTypeAnnotationField)
      return _convertRecordTypeField(node);

    // Parameters
    if (node is analyzer.FormalParameterList)
      return _convertFormalParameterList(node);
    if (node is analyzer.FormalParameter) return _convertFormalParameter(node);

    // Function bodies
    if (node is analyzer.BlockFunctionBody)
      return _convertBlockFunctionBody(node);
    if (node is analyzer.ExpressionFunctionBody)
      return _convertExpressionFunctionBody(node);
    if (node is analyzer.EmptyFunctionBody)
      return _convertEmptyFunctionBody(node);
    if (node is analyzer.NativeFunctionBody)
      return _convertNativeFunctionBody(node);

    // Directives
    if (node is analyzer.ImportDirective) return _convertImportDirective(node);
    if (node is analyzer.ExportDirective) return _convertExportDirective(node);
    if (node is analyzer.PartDirective) return _convertPartDirective(node);
    if (node is analyzer.PartOfDirective) return _convertPartOfDirective(node);
    if (node is analyzer.LibraryDirective)
      return _convertLibraryDirective(node);

    // Misc
    if (node is analyzer.ArgumentList) return _convertArgumentList(node);
    if (node is analyzer.Annotation) return _convertAnnotation(node);
    if (node is analyzer.Comment) return _convertComment(node);
    if (node is analyzer.Label) return _convertLabel(node);
    if (node is analyzer.LabelReference) return _convertLabelReference(node);
    if (node is analyzer.ExtendsClause) return _convertExtendsClause(node);
    if (node is analyzer.ImplementsClause)
      return _convertImplementsClause(node);
    if (node is analyzer.WithClause) return _convertWithClause(node);
    if (node is analyzer.ConstructorName) return _convertConstructorName(node);
    if (node is analyzer.SuperConstructorInvocation)
      return _convertSuperConstructorInvocation(node);
    if (node is analyzer.RedirectingConstructorInvocation)
      return _convertRedirectingConstructorInvocation(node);
    if (node is analyzer.ConstructorFieldInitializer)
      return _convertConstructorFieldInitializer(node);
    if (node is analyzer.AssertInitializer)
      return _convertAssertInitializer(node);
    if (node is analyzer.Configuration) return _convertConfiguration(node);
    if (node is analyzer.DottedName) return _convertDottedName(node);
    if (node is analyzer.ShowCombinator) return _convertShowCombinator(node);
    if (node is analyzer.HideCombinator) return _convertHideCombinator(node);

    // For parts
    if (node is analyzer.ForPartsWithDeclarations)
      return _convertForPartsWithDeclarations(node);
    if (node is analyzer.ForPartsWithExpression)
      return _convertForPartsWithExpression(node);
    if (node is analyzer.ForEachPartsWithDeclaration)
      return _convertForEachPartsWithDeclaration(node);
    if (node is analyzer.ForEachPartsWithIdentifier)
      return _convertForEachPartsWithIdentifier(node);
    if (node is analyzer.ForEachPartsWithPattern)
      return _convertForEachPartsWithPattern(node);
    if (node is analyzer.DeclaredIdentifier)
      return _convertDeclaredIdentifier(node);

    // Switch parts
    if (node is analyzer.SwitchCase) return _convertSwitchCase(node);
    if (node is analyzer.SwitchDefault) return _convertSwitchDefault(node);

    // Catch clause
    if (node is analyzer.CatchClause) return _convertCatchClause(node);

    // Interpolation parts
    if (node is analyzer.InterpolationExpression)
      return _convertInterpolationExpression(node);
    if (node is analyzer.InterpolationString)
      return _convertInterpolationString(node);

    // Switch expressions and pattern cases
    if (node is analyzer.SwitchExpression)
      return _convertSwitchExpression(node);
    if (node is analyzer.SwitchExpressionCase)
      return _convertSwitchExpressionCase(node);
    if (node is analyzer.SwitchPatternCase)
      return _convertSwitchPatternCase(node);

    // Guard / When / CaseClause
    if (node is analyzer.GuardedPattern) return _convertGuardedPattern(node);
    if (node is analyzer.WhenClause) return _convertWhenClause(node);
    if (node is analyzer.CaseClause) return _convertCaseClause(node);

    // Patterns - value patterns
    if (node is analyzer.ConstantPattern) return _convertConstantPattern(node);
    if (node is analyzer.WildcardPattern) return _convertWildcardPattern(node);
    if (node is analyzer.DeclaredVariablePattern)
      return _convertDeclaredVariablePattern(node);
    if (node is analyzer.AssignedVariablePattern)
      return _convertAssignedVariablePattern(node);

    // Patterns - composite patterns
    if (node is analyzer.ObjectPattern) return _convertObjectPattern(node);
    if (node is analyzer.ListPattern) return _convertListPattern(node);
    if (node is analyzer.MapPattern) return _convertMapPattern(node);
    if (node is analyzer.MapPatternEntry) return _convertMapPatternEntry(node);
    if (node is analyzer.RecordPattern) return _convertRecordPattern(node);
    if (node is analyzer.PatternField) return _convertPatternField(node);
    if (node is analyzer.PatternFieldName)
      return _convertPatternFieldName(node);

    // Patterns - logical & postfix patterns
    if (node is analyzer.LogicalOrPattern)
      return _convertLogicalOrPattern(node);
    if (node is analyzer.LogicalAndPattern)
      return _convertLogicalAndPattern(node);
    if (node is analyzer.CastPattern) return _convertCastPattern(node);
    if (node is analyzer.RelationalPattern)
      return _convertRelationalPattern(node);
    if (node is analyzer.NullCheckPattern)
      return _convertNullCheckPattern(node);
    if (node is analyzer.NullAssertPattern)
      return _convertNullAssertPattern(node);
    if (node is analyzer.ParenthesizedPattern)
      return _convertParenthesizedPattern(node);
    if (node is analyzer.RestPatternElement)
      return _convertRestPatternElement(node);

    // Pattern statements / expressions
    if (node is analyzer.PatternAssignment)
      return _convertPatternAssignment(node);
    if (node is analyzer.PatternVariableDeclaration)
      return _convertPatternVariableDeclaration(node);
    if (node is analyzer.PatternVariableDeclarationStatement)
      return _convertPatternVariableDeclarationStatement(node);

    // References
    if (node is analyzer.FunctionReference)
      return _convertFunctionReference(node);
    if (node is analyzer.ConstructorReference)
      return _convertConstructorReference(node);

    // Extension types
    if (node is analyzer.ExtensionTypeDeclaration)
      return _convertExtensionTypeDeclaration(node);

    // Unknown node type - return a placeholder
    return _SUnknownNode(
      offset: node.offset,
      length: node.length,
      originalType: node.runtimeType.toString(),
    );
  }

  // ============================================================================
  // Helper to convert token to SSimpleIdentifier
  // ============================================================================

  SSimpleIdentifier? _tokenToIdentifier(analyzer.Token? token) =>
      token == null ? null : _nameToken(token);

  /// A name the analyzer holds as a token (a declared name, a label, a named
  /// argument's name). It names; it does not read a variable.
  SSimpleIdentifier _nameToken(analyzer.Token token) {
    return SSimpleIdentifier(
      offset: token.offset,
      length: token.length,
      name: token.lexeme,
      inDeclarationContext: true,
    );
  }

  // ============================================================================
  // Declaration converters
  // ============================================================================

  SFunctionDeclaration _convertFunctionDeclaration(
    analyzer.FunctionDeclaration node,
  ) {
    return SFunctionDeclaration(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      metadata: _convertAnnotations(node.metadata),
      returnType: _as<STypeAnnotation>(node.returnType),
      isGetter: node.isGetter,
      isSetter: node.isSetter,
      isExternal: node.externalKeyword != null,
      typeParameters:
          convert(node.functionExpression.typeParameters)
              as STypeParameterList?,
      functionExpression:
          convert(node.functionExpression) as SFunctionExpression?,
    );
  }

  SMethodDeclaration _convertMethodDeclaration(
    analyzer.MethodDeclaration node,
  ) {
    return SMethodDeclaration(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      metadata: _convertAnnotations(node.metadata),
      returnType: _as<STypeAnnotation>(node.returnType),
      isStatic: node.isStatic,
      isAbstract: node.isAbstract,
      isExternal: node.externalKeyword != null,
      isGetter: node.isGetter,
      isSetter: node.isSetter,
      isOperator: node.isOperator,
      typeParameters: convert(node.typeParameters) as STypeParameterList?,
      parameters: convert(node.parameters) as SFormalParameterList?,
      body: _as<SFunctionBody>(node.body),
    );
  }

  SClassDeclaration _convertClassDeclaration(analyzer.ClassDeclaration node) {
    return SClassDeclaration(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      isAbstract: node.abstractKeyword != null,
      isSealed: node.sealedKeyword != null,
      isBase: node.baseKeyword != null,
      isInterface: node.interfaceKeyword != null,
      isFinal: node.finalKeyword != null,
      isMixin: node.mixinKeyword != null,
      namePart: _convertClassNamePart(node.namePart),
      extendsClause: convert(node.extendsClause) as SExtendsClause?,
      withClause: convert(node.withClause) as SWithClause?,
      implementsClause: convert(node.implementsClause) as SImplementsClause?,
      body: _convertClassBody(node.body),
    );
  }

  /// A class-like declaration's name with its type parameters, or an
  /// extension type's primary constructor.
  SClassNamePart _convertClassNamePart(analyzer.ClassNamePart node) {
    return switch (node) {
      analyzer.PrimaryConstructorDeclaration() =>
        SPrimaryConstructorDeclaration(
          offset: node.offset,
          length: node.length,
          typeName: _nameToken(node.typeName),
          typeParameters: convert(node.typeParameters) as STypeParameterList?,
          isConst: node.constKeyword != null,
          constructorName: node.constructorName != null
              ? _tokenToIdentifier(node.constructorName!.name)
              : null,
          formalParameters: _convertFormalParameterList(node.formalParameters),
        ),
      analyzer.NameWithTypeParameters() => SNameWithTypeParameters(
        offset: node.offset,
        length: node.length,
        typeName: _nameToken(node.typeName),
        typeParameters: convert(node.typeParameters) as STypeParameterList?,
      ),
    };
  }

  SClassBody _convertClassBody(analyzer.ClassBody node) {
    return switch (node) {
      analyzer.BlockClassBody() => SBlockClassBody(
        offset: node.offset,
        length: node.length,
        members: _nodesAs<SClassMember>(node.members),
      ),
      analyzer.EmptyClassBody() => SEmptyClassBody(
        offset: node.offset,
        length: node.length,
      ),
    };
  }

  SEnumBody _convertEnumBody(analyzer.EnumBody node) {
    if (node is analyzer.EmptyEnumBody) {
      return SEmptyEnumBody(offset: node.offset, length: node.length);
    }
    return SBlockEnumBody(
      offset: node.offset,
      length: node.length,
      constants: _convertNodes(node.constants).cast<SEnumConstantDeclaration>(),
      members: _nodesAs<SClassMember>(node.members),
    );
  }

  SMixinDeclaration _convertMixinDeclaration(analyzer.MixinDeclaration node) {
    return SMixinDeclaration(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      metadata: _convertAnnotations(node.metadata),
      typeParameters: convert(node.typeParameters) as STypeParameterList?,
      onClause: _convertOnClause(node.onClause),
      implementsClause: convert(node.implementsClause) as SImplementsClause?,
      body: _convertClassBody(node.body),
    );
  }

  SEnumDeclaration _convertEnumDeclaration(analyzer.EnumDeclaration node) {
    return SEnumDeclaration(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      namePart: _convertClassNamePart(node.namePart),
      withClause: convert(node.withClause) as SWithClause?,
      implementsClause: convert(node.implementsClause) as SImplementsClause?,
      body: _convertEnumBody(node.body),
    );
  }

  SExtensionDeclaration _convertExtensionDeclaration(
    analyzer.ExtensionDeclaration node,
  ) {
    return SExtensionDeclaration(
      offset: node.offset,
      length: node.length,
      name: node.name != null ? _tokenToIdentifier(node.name!) : null,
      metadata: _convertAnnotations(node.metadata),
      typeParameters: convert(node.typeParameters) as STypeParameterList?,
      extendedType: _as<STypeAnnotation>(node.onClause?.extendedType),
      body: _convertClassBody(node.body),
    );
  }

  SVariableDeclaration _convertVariableDeclaration(
    analyzer.VariableDeclaration node,
  ) {
    return SVariableDeclaration(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      initializer: _as<SExpression>(node.initializer),
    );
  }

  SVariableDeclarationList _convertVariableDeclarationList(
    analyzer.VariableDeclarationList node,
  ) {
    return SVariableDeclarationList(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      isLate: node.lateKeyword != null,
      isFinal: node.isFinal,
      isConst: node.isConst,
      type: _as<STypeAnnotation>(node.type),
      variables: _convertNodes(node.variables).cast<SVariableDeclaration>(),
    );
  }

  SFieldDeclaration _convertFieldDeclaration(analyzer.FieldDeclaration node) {
    return SFieldDeclaration(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      isStatic: node.isStatic,
      isAbstract: node.abstractKeyword != null,
      isCovariant: node.covariantKeyword != null,
      isExternal: node.externalKeyword != null,
      fields: convert(node.fields) as SVariableDeclarationList?,
    );
  }

  SConstructorDeclaration _convertConstructorDeclaration(
    analyzer.ConstructorDeclaration node,
  ) {
    return SConstructorDeclaration(
      offset: node.offset,
      length: node.length,
      name: node.name != null ? _tokenToIdentifier(node.name!) : null,
      typeName: convert(node.typeName) as SSimpleIdentifier?,
      metadata: _convertAnnotations(node.metadata),
      isConst: node.constKeyword != null,
      isFactory: node.factoryKeyword != null,
      isExternal: node.externalKeyword != null,
      parameters: convert(node.parameters) as SFormalParameterList?,
      redirectedConstructor:
          convert(node.redirectedConstructor) as SConstructorName?,
      initializers: _nodesAs<SConstructorInitializer>(node.initializers),
      body: _as<SFunctionBody>(node.body),
    );
  }

  STopLevelVariableDeclaration _convertTopLevelVariableDeclaration(
    analyzer.TopLevelVariableDeclaration node,
  ) {
    return STopLevelVariableDeclaration(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      isExternal: node.externalKeyword != null,
      variables: convert(node.variables) as SVariableDeclarationList?,
    );
  }

  STypedefDeclaration _convertFunctionTypeAlias(
    analyzer.FunctionTypeAlias node,
  ) {
    return STypedefDeclaration(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      metadata: _convertAnnotations(node.metadata),
      typeParameters: convert(node.typeParameters) as STypeParameterList?,
      type: null,
    );
  }

  STypedefDeclaration _convertGenericTypeAlias(analyzer.GenericTypeAlias node) {
    return STypedefDeclaration(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      metadata: _convertAnnotations(node.metadata),
      typeParameters: convert(node.typeParameters) as STypeParameterList?,
      type: _as<STypeAnnotation>(node.type),
    );
  }

  SEnumConstantDeclaration _convertEnumConstantDeclaration(
    analyzer.EnumConstantDeclaration node,
  ) {
    return SEnumConstantDeclaration(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      metadata: _convertAnnotations(node.metadata),
      arguments: convert(node.arguments?.argumentList) as SArgumentList?,
    );
  }

  // ============================================================================
  // Statement converters
  // ============================================================================

  SBlock _convertBlock(analyzer.Block node) {
    return SBlock(
      offset: node.offset,
      length: node.length,
      statements: _nodesAs<SStatement>(node.statements),
    );
  }

  SFunctionDeclarationStatement _convertFunctionDeclarationStatement(
    analyzer.FunctionDeclarationStatement node,
  ) {
    return SFunctionDeclarationStatement(
      offset: node.offset,
      length: node.length,
      functionDeclaration: _convertFunctionDeclaration(
        node.functionDeclaration,
      ),
    );
  }

  SVariableDeclarationStatement _convertVariableDeclarationStatement(
    analyzer.VariableDeclarationStatement node,
  ) {
    return SVariableDeclarationStatement(
      offset: node.offset,
      length: node.length,
      variables: convert(node.variables) as SVariableDeclarationList?,
    );
  }

  SExpressionStatement _convertExpressionStatement(
    analyzer.ExpressionStatement node,
  ) {
    return SExpressionStatement(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
    );
  }

  SReturnStatement _convertReturnStatement(analyzer.ReturnStatement node) {
    return SReturnStatement(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
    );
  }

  SIfStatement _convertIfStatement(analyzer.IfStatement node) {
    return SIfStatement(
      offset: node.offset,
      length: node.length,
      condition: _as<SExpression>(node.expression),
      thenStatement: _as<SStatement>(node.thenStatement),
      elseStatement: _as<SStatement>(node.elseStatement),
      caseClause: _as<SCaseClause>(node.caseClause),
    );
  }

  SForStatement _convertForStatement(analyzer.ForStatement node) {
    final isAwait = node.awaitKeyword != null;
    SForLoopParts? forLoopParts = _as<SForLoopParts>(node.forLoopParts);

    // Propagate await keyword from ForStatement to ForEachParts
    if (isAwait && forLoopParts != null) {
      if (forLoopParts is SForEachPartsWithDeclaration) {
        forLoopParts = SForEachPartsWithDeclaration(
          offset: forLoopParts.offset,
          length: forLoopParts.length,
          loopVariable: forLoopParts.loopVariable,
          iterable: forLoopParts.iterable,
          isAwait: true,
        );
      } else if (forLoopParts is SForEachPartsWithIdentifier) {
        forLoopParts = SForEachPartsWithIdentifier(
          offset: forLoopParts.offset,
          length: forLoopParts.length,
          identifier: forLoopParts.identifier,
          iterable: forLoopParts.iterable,
          isAwait: true,
        );
      } else if (forLoopParts is SForEachPartsWithPattern) {
        forLoopParts = SForEachPartsWithPattern(
          offset: forLoopParts.offset,
          length: forLoopParts.length,
          pattern: forLoopParts.pattern,
          iterable: forLoopParts.iterable,
          isAwait: true,
          isFinal: forLoopParts.isFinal,
        );
      }
    }

    return SForStatement(
      offset: node.offset,
      length: node.length,
      forLoopParts: forLoopParts,
      body: _as<SStatement>(node.body),
    );
  }

  SForPartsWithDeclarations _convertForPartsWithDeclarations(
    analyzer.ForPartsWithDeclarations node,
  ) {
    return SForPartsWithDeclarations(
      offset: node.offset,
      length: node.length,
      variables: convert(node.variables) as SVariableDeclarationList?,
      condition: _as<SExpression>(node.condition),
      updaters: _nodesAs<SExpression>(node.updaters),
    );
  }

  SForPartsWithExpression _convertForPartsWithExpression(
    analyzer.ForPartsWithExpression node,
  ) {
    return SForPartsWithExpression(
      offset: node.offset,
      length: node.length,
      initialization: _as<SExpression>(node.initialization),
      condition: _as<SExpression>(node.condition),
      updaters: _nodesAs<SExpression>(node.updaters),
    );
  }

  SForEachPartsWithDeclaration _convertForEachPartsWithDeclaration(
    analyzer.ForEachPartsWithDeclaration node,
  ) {
    return SForEachPartsWithDeclaration(
      offset: node.offset,
      length: node.length,
      loopVariable: convert(node.loopVariable) as SDeclaredIdentifier?,
      iterable: _as<SExpression>(node.iterable),
    );
  }

  SForEachPartsWithIdentifier _convertForEachPartsWithIdentifier(
    analyzer.ForEachPartsWithIdentifier node,
  ) {
    return SForEachPartsWithIdentifier(
      offset: node.offset,
      length: node.length,
      identifier: convert(node.identifier) as SSimpleIdentifier?,
      iterable: _as<SExpression>(node.iterable),
    );
  }

  SForEachPartsWithPattern _convertForEachPartsWithPattern(
    analyzer.ForEachPartsWithPattern node,
  ) {
    final isFinal = node.keyword.lexeme == 'final';
    return SForEachPartsWithPattern(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern),
      iterable: _as<SExpression>(node.iterable),
      isFinal: isFinal,
    );
  }

  SDeclaredIdentifier _convertDeclaredIdentifier(
    analyzer.DeclaredIdentifier node,
  ) {
    return SDeclaredIdentifier(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      isFinal: node.isFinal,
      isConst: node.isConst,
      type: _as<STypeAnnotation>(node.type),
      identifier: _tokenToIdentifier(node.name),
    );
  }

  SWhileStatement _convertWhileStatement(analyzer.WhileStatement node) {
    return SWhileStatement(
      offset: node.offset,
      length: node.length,
      condition: _as<SExpression>(node.condition),
      body: _as<SStatement>(node.body),
    );
  }

  SDoStatement _convertDoStatement(analyzer.DoStatement node) {
    return SDoStatement(
      offset: node.offset,
      length: node.length,
      body: _as<SStatement>(node.body),
      condition: _as<SExpression>(node.condition),
    );
  }

  SSwitchStatement _convertSwitchStatement(analyzer.SwitchStatement node) {
    final members = <SSwitchMember>[];
    for (final member in node.members) {
      final converted = convert(member);
      if (converted != null) {
        members.add(converted as SSwitchMember);
      }
    }
    return SSwitchStatement(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
      members: members,
    );
  }

  SSwitchCase _convertSwitchCase(analyzer.SwitchCase node) {
    return SSwitchCase(
      offset: node.offset,
      length: node.length,
      labels: _convertNodes(node.labels).cast<SLabel>(),
      expression: _as<SExpression>(node.expression),
      statements: _nodesAs<SStatement>(node.statements),
    );
  }

  SSwitchDefault _convertSwitchDefault(analyzer.SwitchDefault node) {
    return SSwitchDefault(
      offset: node.offset,
      length: node.length,
      labels: _convertNodes(node.labels).cast<SLabel>(),
      statements: _nodesAs<SStatement>(node.statements),
    );
  }

  STryStatement _convertTryStatement(analyzer.TryStatement node) {
    return STryStatement(
      offset: node.offset,
      length: node.length,
      body: convert(node.body) as SBlock?,
      catchClauses: _convertNodes(node.catchClauses).cast<SCatchClause>(),
      finallyBlock: convert(node.finallyBlock) as SBlock?,
    );
  }

  SCatchClause _convertCatchClause(analyzer.CatchClause node) {
    return SCatchClause(
      offset: node.offset,
      length: node.length,
      exceptionType: _as<STypeAnnotation>(node.exceptionType),
      exceptionParameter: node.exceptionParameter != null
          ? _tokenToIdentifier(node.exceptionParameter!.name)
          : null,
      stackTraceParameter: node.stackTraceParameter != null
          ? _tokenToIdentifier(node.stackTraceParameter!.name)
          : null,
      body: convert(node.body) as SBlock?,
    );
  }

  SBreakStatement _convertBreakStatement(analyzer.BreakStatement node) {
    return SBreakStatement(
      offset: node.offset,
      length: node.length,
      label: convert(node.label) as SLabelReference?,
    );
  }

  SContinueStatement _convertContinueStatement(
    analyzer.ContinueStatement node,
  ) {
    return SContinueStatement(
      offset: node.offset,
      length: node.length,
      label: convert(node.label) as SLabelReference?,
    );
  }

  SAssertStatement _convertAssertStatement(analyzer.AssertStatement node) {
    return SAssertStatement(
      offset: node.offset,
      length: node.length,
      condition: _as<SExpression>(node.condition),
      message: _as<SExpression>(node.message),
    );
  }

  SYieldStatement _convertYieldStatement(analyzer.YieldStatement node) {
    return SYieldStatement(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
      isStar: node.star != null,
    );
  }

  SLabeledStatement _convertLabeledStatement(analyzer.LabeledStatement node) {
    return SLabeledStatement(
      offset: node.offset,
      length: node.length,
      labels: _convertNodes(node.labels).cast<SLabel>(),
      statement: _as<SStatement>(node.statement),
    );
  }

  SEmptyStatement _convertEmptyStatement(analyzer.EmptyStatement node) {
    return SEmptyStatement(offset: node.offset, length: node.length);
  }

  // ============================================================================
  // Expression converters
  // ============================================================================

  SSimpleIdentifier _convertSimpleIdentifier(analyzer.SimpleIdentifier node) {
    return SSimpleIdentifier(
      offset: node.offset,
      length: node.length,
      name: node.name,
      inDeclarationContext: node.inDeclarationContext(),
    );
  }

  SPrefixedIdentifier _convertPrefixedIdentifier(
    analyzer.PrefixedIdentifier node,
  ) {
    return SPrefixedIdentifier(
      offset: node.offset,
      length: node.length,
      prefix: convert(node.prefix) as SSimpleIdentifier?,
      identifier: convert(node.identifier) as SSimpleIdentifier?,
    );
  }

  SBinaryExpression _convertBinaryExpression(analyzer.BinaryExpression node) {
    return SBinaryExpression(
      offset: node.offset,
      length: node.length,
      leftOperand: _as<SExpression>(node.leftOperand),
      operator: node.operator.lexeme,
      rightOperand: _as<SExpression>(node.rightOperand),
    );
  }

  SPrefixExpression _convertPrefixExpression(analyzer.PrefixExpression node) {
    return SPrefixExpression(
      offset: node.offset,
      length: node.length,
      operator: node.operator.lexeme,
      operand: _as<SExpression>(node.operand),
    );
  }

  SPostfixExpression _convertPostfixExpression(
    analyzer.PostfixExpression node,
  ) {
    return SPostfixExpression(
      offset: node.offset,
      length: node.length,
      operand: _as<SExpression>(node.operand),
      operator: node.operator.lexeme,
    );
  }

  SConditionalExpression _convertConditionalExpression(
    analyzer.ConditionalExpression node,
  ) {
    return SConditionalExpression(
      offset: node.offset,
      length: node.length,
      condition: _as<SExpression>(node.condition),
      thenExpression: _as<SExpression>(node.thenExpression),
      elseExpression: _as<SExpression>(node.elseExpression),
    );
  }

  SAssignmentExpression _convertAssignmentExpression(
    analyzer.AssignmentExpression node,
  ) {
    return SAssignmentExpression(
      offset: node.offset,
      length: node.length,
      leftHandSide: _as<SExpression>(node.leftHandSide),
      operator: node.operator.lexeme,
      rightHandSide: _as<SExpression>(node.rightHandSide),
    );
  }

  SMethodInvocation _convertMethodInvocation(analyzer.MethodInvocation node) {
    return SMethodInvocation(
      offset: node.offset,
      length: node.length,
      target: _as<SExpression>(node.target),
      operator: node.operator?.lexeme,
      methodName: convert(node.methodName) as SSimpleIdentifier?,
      typeArguments: convert(node.typeArguments) as STypeArgumentList?,
      argumentList: convert(node.argumentList) as SArgumentList?,
    );
  }

  SFunctionExpressionInvocation _convertFunctionExpressionInvocation(
    analyzer.FunctionExpressionInvocation node,
  ) {
    return SFunctionExpressionInvocation(
      offset: node.offset,
      length: node.length,
      function: _as<SExpression>(node.function),
      typeArguments: convert(node.typeArguments) as STypeArgumentList?,
      argumentList: convert(node.argumentList) as SArgumentList?,
    );
  }

  SIndexExpression _convertIndexExpression(analyzer.IndexExpression node) {
    return SIndexExpression(
      offset: node.offset,
      length: node.length,
      target: _as<SExpression>(node.target),
      index: _as<SExpression>(node.index),
      isNullAware: node.question != null,
    );
  }

  SPropertyAccess _convertPropertyAccess(analyzer.PropertyAccess node) {
    return SPropertyAccess(
      offset: node.offset,
      length: node.length,
      target: _as<SExpression>(node.target),
      operator: node.operator.lexeme,
      propertyName: convert(node.propertyName) as SSimpleIdentifier?,
    );
  }

  SParenthesizedExpression _convertParenthesizedExpression(
    analyzer.ParenthesizedExpression node,
  ) {
    return SParenthesizedExpression(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
    );
  }

  SFunctionExpression _convertFunctionExpression(
    analyzer.FunctionExpression node,
  ) {
    return SFunctionExpression(
      offset: node.offset,
      length: node.length,
      typeParameters: convert(node.typeParameters) as STypeParameterList?,
      parameters: convert(node.parameters) as SFormalParameterList?,
      body: _as<SFunctionBody>(node.body),
    );
  }

  SInstanceCreationExpression _convertInstanceCreationExpression(
    analyzer.InstanceCreationExpression node,
  ) {
    return SInstanceCreationExpression(
      offset: node.offset,
      length: node.length,
      isConst: node.isConst,
      constructorName: convert(node.constructorName) as SConstructorName?,
      argumentList: convert(node.argumentList) as SArgumentList?,
    );
  }

  SThisExpression _convertThisExpression(analyzer.ThisExpression node) {
    return SThisExpression(offset: node.offset, length: node.length);
  }

  SSuperExpression _convertSuperExpression(analyzer.SuperExpression node) {
    return SSuperExpression(offset: node.offset, length: node.length);
  }

  SThrowExpression _convertThrowExpression(analyzer.ThrowExpression node) {
    return SThrowExpression(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
    );
  }

  SAwaitExpression _convertAwaitExpression(analyzer.AwaitExpression node) {
    return SAwaitExpression(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
    );
  }

  SAsExpression _convertAsExpression(analyzer.AsExpression node) {
    return SAsExpression(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
      type: _as<STypeAnnotation>(node.type),
    );
  }

  SIsExpression _convertIsExpression(analyzer.IsExpression node) {
    return SIsExpression(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
      isNot: node.notOperator != null,
      type: _as<STypeAnnotation>(node.type),
    );
  }

  SCascadeExpression _convertCascadeExpression(
    analyzer.CascadeExpression node,
  ) {
    return SCascadeExpression(
      offset: node.offset,
      length: node.length,
      target: _as<SExpression>(node.target),
      cascadeSections: _nodesAs<SExpression>(node.cascadeSections),
    );
  }

  SRethrowExpression _convertRethrowExpression(
    analyzer.RethrowExpression node,
  ) {
    return SRethrowExpression(offset: node.offset, length: node.length);
  }

  SNamedArgument _convertNamedArgument(analyzer.NamedArgument node) {
    return SNamedArgument(
      offset: node.offset,
      length: node.length,
      name: _nameToken(node.name),
      argumentExpression: _as<SExpression>(node.argumentExpression)!,
    );
  }

  SRecordLiteralNamedField _convertRecordLiteralNamedField(
    analyzer.RecordLiteralNamedField node,
  ) {
    return SRecordLiteralNamedField(
      offset: node.offset,
      length: node.length,
      name: _nameToken(node.name),
      fieldExpression: _as<SExpression>(node.fieldExpression)!,
    );
  }

  SSpreadElement _convertSpreadElement(analyzer.SpreadElement node) {
    return SSpreadElement(
      offset: node.offset,
      length: node.length,
      isNullAware: node.spreadOperator.lexeme == '...?',
      expression: _as<SExpression>(node.expression),
    );
  }

  SNullAwareElement _convertNullAwareElement(analyzer.NullAwareElement node) {
    return SNullAwareElement(
      offset: node.offset,
      length: node.length,
      value: _as<SExpression>(node.value),
    );
  }

  SIfElement _convertIfElement(analyzer.IfElement node) {
    return SIfElement(
      offset: node.offset,
      length: node.length,
      condition: _as<SExpression>(node.expression),
      thenElement: _as<SCollectionElement>(node.thenElement),
      elseElement: _as<SCollectionElement>(node.elseElement),
      // ghissues85 (GitHub #27): `[if (x case final c) c]`.
      caseClause: _as<SCaseClause>(node.caseClause),
    );
  }

  SForElement _convertForElement(analyzer.ForElement node) {
    return SForElement(
      offset: node.offset,
      length: node.length,
      forLoopParts: _as<SForLoopParts>(node.forLoopParts),
      body: _as<SCollectionElement>(node.body),
    );
  }

  // ============================================================================
  // Literal converters
  // ============================================================================

  SIntegerLiteral _convertIntegerLiteral(analyzer.IntegerLiteral node) {
    return SIntegerLiteral(
      offset: node.offset,
      length: node.length,
      value: node.value ?? 0,
    );
  }

  SDoubleLiteral _convertDoubleLiteral(analyzer.DoubleLiteral node) {
    return SDoubleLiteral(
      offset: node.offset,
      length: node.length,
      value: node.value,
    );
  }

  SBooleanLiteral _convertBooleanLiteral(analyzer.BooleanLiteral node) {
    return SBooleanLiteral(
      offset: node.offset,
      length: node.length,
      value: node.value,
    );
  }

  SSimpleStringLiteral _convertSimpleStringLiteral(
    analyzer.SimpleStringLiteral node,
  ) {
    return SSimpleStringLiteral(
      offset: node.offset,
      length: node.length,
      value: node.value,
      isMultiline: node.isMultiline,
      isRaw: node.isRaw,
    );
  }

  SStringInterpolation _convertStringInterpolation(
    analyzer.StringInterpolation node,
  ) {
    return SStringInterpolation(
      offset: node.offset,
      length: node.length,
      elements: _nodesAs<SInterpolationElement>(node.elements),
    );
  }

  SInterpolationExpression _convertInterpolationExpression(
    analyzer.InterpolationExpression node,
  ) {
    return SInterpolationExpression(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression),
    );
  }

  SInterpolationString _convertInterpolationString(
    analyzer.InterpolationString node,
  ) {
    return SInterpolationString(
      offset: node.offset,
      length: node.length,
      value: node.value,
    );
  }

  SAdjacentStrings _convertAdjacentStrings(analyzer.AdjacentStrings node) {
    return SAdjacentStrings(
      offset: node.offset,
      length: node.length,
      strings: _nodesAs<SStringLiteral>(node.strings),
    );
  }

  SNullLiteral _convertNullLiteral(analyzer.NullLiteral node) {
    return SNullLiteral(offset: node.offset, length: node.length);
  }

  SListLiteral _convertListLiteral(analyzer.ListLiteral node) {
    return SListLiteral(
      offset: node.offset,
      length: node.length,
      isConst: node.constKeyword != null,
      inConstantContext: node.inConstantContext,
      typeArguments: convert(node.typeArguments) as STypeArgumentList?,
      elements: _nodesAs<SCollectionElement>(node.elements),
    );
  }

  SSetOrMapLiteral _convertSetOrMapLiteral(analyzer.SetOrMapLiteral node) {
    return SSetOrMapLiteral(
      offset: node.offset,
      length: node.length,
      isConst: node.constKeyword != null,
      inConstantContext: node.inConstantContext,
      isMap: node.isMap,
      isSet: node.isSet,
      typeArguments: convert(node.typeArguments) as STypeArgumentList?,
      elements: _nodesAs<SCollectionElement>(node.elements),
    );
  }

  SMapLiteralEntry _convertMapLiteralEntry(analyzer.MapLiteralEntry node) {
    return SMapLiteralEntry(
      offset: node.offset,
      length: node.length,
      key: _as<SExpression>(node.key),
      value: _as<SExpression>(node.value),
    );
  }

  SSymbolLiteral _convertSymbolLiteral(analyzer.SymbolLiteral node) {
    final components = node.components.map((t) => t.lexeme).join('.');
    return SSymbolLiteral(
      offset: node.offset,
      length: node.length,
      value: components,
    );
  }

  SRecordLiteral _convertRecordLiteral(analyzer.RecordLiteral node) {
    return SRecordLiteral(
      offset: node.offset,
      length: node.length,
      isConst: node.constKeyword != null,
      fields: _nodesAs<SRecordLiteralField>(node.fields),
    );
  }

  // ============================================================================
  // Type converters
  // ============================================================================

  SNamedType _convertNamedType(analyzer.NamedType node) {
    return SNamedType(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      typeArguments: convert(node.typeArguments) as STypeArgumentList?,
      isNullable: node.question != null,
      importPrefix: node.importPrefix != null
          ? _tokenToIdentifier(node.importPrefix!.name)
          : null,
    );
  }

  SGenericFunctionType _convertGenericFunctionType(
    analyzer.GenericFunctionType node,
  ) {
    return SGenericFunctionType(
      offset: node.offset,
      length: node.length,
      returnType: _as<STypeAnnotation>(node.returnType),
      typeParameters: convert(node.typeParameters) as STypeParameterList?,
      parameters: convert(node.parameters) as SFormalParameterList?,
      isNullable: node.question != null,
    );
  }

  STypeArgumentList _convertTypeArgumentList(analyzer.TypeArgumentList node) {
    return STypeArgumentList(
      offset: node.offset,
      length: node.length,
      arguments: _nodesAs<STypeAnnotation>(node.arguments),
    );
  }

  STypeParameterList _convertTypeParameterList(
    analyzer.TypeParameterList node,
  ) {
    return STypeParameterList(
      offset: node.offset,
      length: node.length,
      typeParameters: _convertNodes(node.typeParameters).cast<STypeParameter>(),
    );
  }

  STypeParameter _convertTypeParameter(analyzer.TypeParameter node) {
    return STypeParameter(
      offset: node.offset,
      length: node.length,
      name: _tokenToIdentifier(node.name),
      bound: _as<STypeAnnotation>(node.bound),
    );
  }

  SRecordTypeAnnotation _convertRecordTypeAnnotation(
    analyzer.RecordTypeAnnotation node,
  ) {
    return SRecordTypeAnnotation(
      offset: node.offset,
      length: node.length,
      positionalFields: node.positionalFields
          .map(_convertRecordTypeField)
          .toList(),
      namedFields:
          node.namedFields?.fields.map(_convertRecordTypeField).toList() ??
          const [],
      isNullable: node.question != null,
    );
  }

  SRecordTypeField _convertRecordTypeField(
    analyzer.RecordTypeAnnotationField node,
  ) {
    return SRecordTypeField(
      offset: node.offset,
      length: node.length,
      type: _as<STypeAnnotation>(node.type),
      name: node is analyzer.RecordTypeAnnotationNamedField
          ? _tokenToIdentifier(node.name)
          : null,
    );
  }

  // ============================================================================
  // Parameter converters
  // ============================================================================

  SFormalParameterList _convertFormalParameterList(
    analyzer.FormalParameterList node,
  ) {
    return SFormalParameterList(
      offset: node.offset,
      length: node.length,
      parameters: _nodesAs<SFormalParameter>(node.parameters),
    );
  }

  /// One formal parameter. analyzer 13 folded the default-value wrapper and
  /// the function-typed shape into the parameter itself, so this copies its
  /// kind, its default clause and its function-typed suffix field for field.
  SFormalParameter _convertFormalParameter(analyzer.FormalParameter node) {
    final metadata = _convertAnnotations(node.metadata);
    final type = _as<STypeAnnotation>(node.type);
    final name = node.name != null ? _tokenToIdentifier(node.name!) : null;
    final isConst = node.isConst;
    final isFinal = node.isFinal;
    final isCovariant = node.covariantKeyword != null;
    final isRequired = node.isRequired;
    final isNamed = node.isNamed;
    final defaultClause = node.defaultClause == null
        ? null
        : SFormalParameterDefaultClause(
            offset: node.defaultClause!.offset,
            length: node.defaultClause!.length,
            value: _as<SExpression>(node.defaultClause!.value)!,
          );
    final suffix = node.functionTypedSuffix;
    final functionTypedSuffix = suffix == null
        ? null
        : SFunctionTypedFormalParameterSuffix(
            offset: suffix.offset,
            length: suffix.length,
            typeParameters:
                convert(suffix.typeParameters) as STypeParameterList?,
            formalParameters: _convertFormalParameterList(
              suffix.formalParameters,
            ),
            isNullable: suffix.question != null,
          );
    return switch (node) {
      analyzer.FieldFormalParameter() => SFieldFormalParameter(
        offset: node.offset,
        length: node.length,
        metadata: metadata,
        type: type,
        name: name,
        isConst: isConst,
        isFinal: isFinal,
        isCovariant: isCovariant,
        isRequired: isRequired,
        isNamed: isNamed,
        defaultClause: defaultClause,
        functionTypedSuffix: functionTypedSuffix,
      ),
      analyzer.SuperFormalParameter() => SSuperFormalParameter(
        offset: node.offset,
        length: node.length,
        metadata: metadata,
        type: type,
        name: name,
        isConst: isConst,
        isFinal: isFinal,
        isCovariant: isCovariant,
        isRequired: isRequired,
        isNamed: isNamed,
        defaultClause: defaultClause,
        functionTypedSuffix: functionTypedSuffix,
      ),
      _ => SRegularFormalParameter(
        offset: node.offset,
        length: node.length,
        metadata: metadata,
        type: type,
        name: name,
        isConst: isConst,
        isFinal: isFinal,
        isCovariant: isCovariant,
        isRequired: isRequired,
        isNamed: isNamed,
        defaultClause: defaultClause,
        functionTypedSuffix: functionTypedSuffix,
      ),
    };
  }

  // ============================================================================
  // Function body converters
  // ============================================================================

  SBlockFunctionBody _convertBlockFunctionBody(
    analyzer.BlockFunctionBody node,
  ) {
    return SBlockFunctionBody(
      offset: node.offset,
      length: node.length,
      isAsync: node.isAsynchronous,
      isGenerator: node.isGenerator,
      block: convert(node.block) as SBlock?,
    );
  }

  SExpressionFunctionBody _convertExpressionFunctionBody(
    analyzer.ExpressionFunctionBody node,
  ) {
    return SExpressionFunctionBody(
      offset: node.offset,
      length: node.length,
      isAsync: node.isAsynchronous,
      expression: _as<SExpression>(node.expression),
    );
  }

  SEmptyFunctionBody _convertEmptyFunctionBody(
    analyzer.EmptyFunctionBody node,
  ) {
    return SEmptyFunctionBody(offset: node.offset, length: node.length);
  }

  SNativeFunctionBody _convertNativeFunctionBody(
    analyzer.NativeFunctionBody node,
  ) {
    return SNativeFunctionBody(
      offset: node.offset,
      length: node.length,
      stringLiteral: convert(node.stringLiteral) as SSimpleStringLiteral?,
    );
  }

  // ============================================================================
  // Directive converters
  // ============================================================================

  SImportDirective _convertImportDirective(analyzer.ImportDirective node) {
    return SImportDirective(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      uri: _as<SStringLiteral>(node.uri),
      prefix: node.prefix != null
          ? _convertSimpleIdentifier(node.prefix!)
          : null,
      isDeferred: node.deferredKeyword != null,
      configurations: _nodesAs<SConfiguration>(node.configurations),
      combinators: _nodesAs<SCombinator>(node.combinators),
    );
  }

  SExportDirective _convertExportDirective(analyzer.ExportDirective node) {
    return SExportDirective(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      uri: _as<SStringLiteral>(node.uri),
      configurations: _nodesAs<SConfiguration>(node.configurations),
      combinators: _nodesAs<SCombinator>(node.combinators),
    );
  }

  SPartDirective _convertPartDirective(analyzer.PartDirective node) {
    return SPartDirective(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      uri: _as<SStringLiteral>(node.uri),
    );
  }

  SPartOfDirective _convertPartOfDirective(analyzer.PartOfDirective node) {
    return SPartOfDirective(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      libraryName: node.libraryName == null
          ? null
          : _convertDottedName(node.libraryName!),
      uri: _as<SStringLiteral>(node.uri),
    );
  }

  SLibraryDirective _convertLibraryDirective(analyzer.LibraryDirective node) {
    return SLibraryDirective(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      name: node.name == null ? null : _convertDottedName(node.name!),
    );
  }

  /// A conditional branch of an import or export:
  /// `if (dart.library.io) 'io.dart'`.
  ///
  /// The condition is copied, not evaluated — which branch applies depends on
  /// the target platform, which this converter does not know.
  SConfiguration _convertConfiguration(analyzer.Configuration node) {
    return SConfiguration(
      offset: node.offset,
      length: node.length,
      name: _convertDottedName(node.name),
      value: _as<SStringLiteral>(node.value),
      uri: _as<SStringLiteral>(node.uri),
    );
  }

  SDottedName _convertDottedName(analyzer.DottedName node) {
    return SDottedName(
      offset: node.offset,
      length: node.length,
      // analyzer 14's `tokens` include the periods; the mirror keeps the
      // names only, as analyzer 10's `components` did.
      components: node.tokens
          .where((t) => t.type != analyzer.TokenType.PERIOD)
          .map(_nameToken)
          .toList(),
    );
  }

  SShowCombinator _convertShowCombinator(analyzer.ShowCombinator node) {
    return SShowCombinator(
      offset: node.offset,
      length: node.length,
      shownNames: node.shownNames.map(_convertSimpleIdentifier).toList(),
    );
  }

  SHideCombinator _convertHideCombinator(analyzer.HideCombinator node) {
    return SHideCombinator(
      offset: node.offset,
      length: node.length,
      hiddenNames: node.hiddenNames.map(_convertSimpleIdentifier).toList(),
    );
  }

  // ============================================================================
  // Misc converters
  // ============================================================================

  SArgumentList _convertArgumentList(analyzer.ArgumentList node) {
    return SArgumentList(
      offset: node.offset,
      length: node.length,
      arguments: _nodesAs<SArgument>(node.arguments),
    );
  }

  SAnnotation _convertAnnotation(analyzer.Annotation node) {
    return SAnnotation(
      offset: node.offset,
      length: node.length,
      // ghissues78 (GitHub #22): `@m.useResult` has a prefixed name.
      name: convert(node.name) as SIdentifier?,
      typeArguments: convert(node.typeArguments) as STypeArgumentList?,
      constructorName: node.constructorName != null
          ? convert(node.constructorName!) as SSimpleIdentifier?
          : null,
      arguments: convert(node.arguments) as SArgumentList?,
    );
  }

  SComment _convertComment(analyzer.Comment node) {
    // Collect all tokens as content
    final buffer = StringBuffer();
    var token = node.beginToken;
    while (true) {
      buffer.write(token.lexeme);
      if (token == node.endToken) break;
      final next = token.next;
      if (next == null) break;
      token = next;
    }

    String commentType;
    final lexeme = node.beginToken.lexeme;
    if (lexeme.startsWith('///') || lexeme.startsWith('/**')) {
      commentType = 'documentation';
    } else if (lexeme.startsWith('//')) {
      commentType = 'line';
    } else {
      commentType = 'block';
    }

    return SComment(
      offset: node.offset,
      length: node.length,
      content: buffer.toString(),
      commentType: commentType,
    );
  }

  SLabel _convertLabel(analyzer.Label node) {
    return SLabel(
      offset: node.offset,
      length: node.length,
      name: _nameToken(node.name),
    );
  }

  SLabelReference _convertLabelReference(analyzer.LabelReference node) {
    return SLabelReference(
      offset: node.offset,
      length: node.length,
      name: _nameToken(node.name),
    );
  }

  SExtendsClause _convertExtendsClause(analyzer.ExtendsClause node) {
    return SExtendsClause(
      offset: node.offset,
      length: node.length,
      superclass: convert(node.superclass) as SNamedType?,
    );
  }

  SImplementsClause _convertImplementsClause(analyzer.ImplementsClause node) {
    return SImplementsClause(
      offset: node.offset,
      length: node.length,
      interfaces: _convertNodes(node.interfaces).cast<SNamedType>(),
    );
  }

  SWithClause _convertWithClause(analyzer.WithClause node) {
    return SWithClause(
      offset: node.offset,
      length: node.length,
      mixinTypes: _convertNodes(node.mixinTypes).cast<SNamedType>(),
    );
  }

  SOnClause? _convertOnClause(analyzer.MixinOnClause? node) {
    if (node == null) return null;
    return SOnClause(
      offset: node.offset,
      length: node.length,
      superclassConstraints: _convertNodes(
        node.superclassConstraints,
      ).cast<SNamedType>(),
    );
  }

  SConstructorName _convertConstructorName(analyzer.ConstructorName node) {
    return SConstructorName(
      offset: node.offset,
      length: node.length,
      type: convert(node.type) as SNamedType?,
      name: node.name != null
          ? convert(node.name!) as SSimpleIdentifier?
          : null,
    );
  }

  SSuperConstructorInvocation _convertSuperConstructorInvocation(
    analyzer.SuperConstructorInvocation node,
  ) {
    return SSuperConstructorInvocation(
      offset: node.offset,
      length: node.length,
      constructorName: node.constructorName != null
          ? convert(node.constructorName!) as SSimpleIdentifier?
          : null,
      argumentList: convert(node.argumentList) as SArgumentList?,
    );
  }

  SRedirectingConstructorInvocation _convertRedirectingConstructorInvocation(
    analyzer.RedirectingConstructorInvocation node,
  ) {
    return SRedirectingConstructorInvocation(
      offset: node.offset,
      length: node.length,
      constructorName: node.constructorName != null
          ? convert(node.constructorName!) as SSimpleIdentifier?
          : null,
      argumentList: convert(node.argumentList) as SArgumentList?,
    );
  }

  SConstructorFieldInitializer _convertConstructorFieldInitializer(
    analyzer.ConstructorFieldInitializer node,
  ) {
    return SConstructorFieldInitializer(
      offset: node.offset,
      length: node.length,
      fieldName: convert(node.fieldName) as SSimpleIdentifier?,
      expression: _as<SExpression>(node.expression),
    );
  }

  SAssertInitializer _convertAssertInitializer(
    analyzer.AssertInitializer node,
  ) {
    return SAssertInitializer(
      offset: node.offset,
      length: node.length,
      condition: _as<SExpression>(node.condition),
      message: _as<SExpression>(node.message),
    );
  }

  // ============================================================================
  // Switch expression & pattern case converters
  // ============================================================================

  SSwitchExpression _convertSwitchExpression(analyzer.SwitchExpression node) {
    return SSwitchExpression(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression)!,
      cases: _nodesAs<SSwitchExpressionCase>(node.cases),
    );
  }

  SSwitchExpressionCase _convertSwitchExpressionCase(
    analyzer.SwitchExpressionCase node,
  ) {
    return SSwitchExpressionCase(
      offset: node.offset,
      length: node.length,
      guardedPattern: _as<SGuardedPattern>(node.guardedPattern)!,
      expression: _as<SExpression>(node.expression)!,
    );
  }

  SSwitchPatternCase _convertSwitchPatternCase(
    analyzer.SwitchPatternCase node,
  ) {
    return SSwitchPatternCase(
      offset: node.offset,
      length: node.length,
      labels: _convertNodes(node.labels).cast<SLabel>(),
      guardedPattern: _as<SGuardedPattern>(node.guardedPattern)!,
      statements: _nodesAs<SStatement>(node.statements),
    );
  }

  // ============================================================================
  // Guard / When / CaseClause converters
  // ============================================================================

  SGuardedPattern _convertGuardedPattern(analyzer.GuardedPattern node) {
    return SGuardedPattern(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern)!,
      whenClause: _as<SWhenClause>(node.whenClause),
    );
  }

  SWhenClause _convertWhenClause(analyzer.WhenClause node) {
    return SWhenClause(
      offset: node.offset,
      length: node.length,
      expression: _as<SExpression>(node.expression)!,
    );
  }

  SCaseClause _convertCaseClause(analyzer.CaseClause node) {
    return SCaseClause(
      offset: node.offset,
      length: node.length,
      guardedPattern: _as<SGuardedPattern>(node.guardedPattern)!,
    );
  }

  // ============================================================================
  // Pattern converters - value patterns
  // ============================================================================

  SConstantPattern _convertConstantPattern(analyzer.ConstantPattern node) {
    return SConstantPattern(
      offset: node.offset,
      length: node.length,
      constKeyword: node.constKeyword?.lexeme,
      expression: _as<SExpression>(node.expression)!,
    );
  }

  SWildcardPattern _convertWildcardPattern(analyzer.WildcardPattern node) {
    return SWildcardPattern(
      offset: node.offset,
      length: node.length,
      keyword: node.keyword?.lexeme,
      name: node.name.lexeme,
      type: _as<STypeAnnotation>(node.type),
    );
  }

  SDeclaredVariablePattern _convertDeclaredVariablePattern(
    analyzer.DeclaredVariablePattern node,
  ) {
    return SDeclaredVariablePattern(
      offset: node.offset,
      length: node.length,
      keyword: node.keyword?.lexeme,
      name: node.name.lexeme,
      type: _as<STypeAnnotation>(node.type),
    );
  }

  SAssignedVariablePattern _convertAssignedVariablePattern(
    analyzer.AssignedVariablePattern node,
  ) {
    return SAssignedVariablePattern(
      offset: node.offset,
      length: node.length,
      name: node.name.lexeme,
    );
  }

  // ============================================================================
  // Pattern converters - composite patterns
  // ============================================================================

  SObjectPattern _convertObjectPattern(analyzer.ObjectPattern node) {
    return SObjectPattern(
      offset: node.offset,
      length: node.length,
      type: _as<SNamedType>(node.type)!,
      fields: _nodesAs<SPatternField>(node.fields),
    );
  }

  SListPattern _convertListPattern(analyzer.ListPattern node) {
    return SListPattern(
      offset: node.offset,
      length: node.length,
      typeArguments: _as<STypeArgumentList>(node.typeArguments),
      elements: _nodesAs<SAstNode>(node.elements),
    );
  }

  SMapPattern _convertMapPattern(analyzer.MapPattern node) {
    return SMapPattern(
      offset: node.offset,
      length: node.length,
      typeArguments: _as<STypeArgumentList>(node.typeArguments),
      elements: _nodesAs<SAstNode>(node.elements),
    );
  }

  SMapPatternEntry _convertMapPatternEntry(analyzer.MapPatternEntry node) {
    return SMapPatternEntry(
      offset: node.offset,
      length: node.length,
      key: _as<SExpression>(node.key)!,
      value: _as<SDartPattern>(node.value)!,
    );
  }

  SRecordPattern _convertRecordPattern(analyzer.RecordPattern node) {
    return SRecordPattern(
      offset: node.offset,
      length: node.length,
      fields: _nodesAs<SPatternField>(node.fields),
    );
  }

  SPatternField _convertPatternField(analyzer.PatternField node) {
    return SPatternField(
      offset: node.offset,
      length: node.length,
      name: _as<SPatternFieldName>(node.name),
      pattern: _as<SDartPattern>(node.pattern)!,
    );
  }

  SPatternFieldName _convertPatternFieldName(analyzer.PatternFieldName node) {
    return SPatternFieldName(
      offset: node.offset,
      length: node.length,
      name: node.name?.lexeme,
    );
  }

  // ============================================================================
  // Pattern converters - logical & postfix patterns
  // ============================================================================

  SLogicalOrPattern _convertLogicalOrPattern(analyzer.LogicalOrPattern node) {
    return SLogicalOrPattern(
      offset: node.offset,
      length: node.length,
      leftOperand: _as<SDartPattern>(node.leftOperand)!,
      operator: node.operator.lexeme,
      rightOperand: _as<SDartPattern>(node.rightOperand)!,
    );
  }

  SLogicalAndPattern _convertLogicalAndPattern(
    analyzer.LogicalAndPattern node,
  ) {
    return SLogicalAndPattern(
      offset: node.offset,
      length: node.length,
      leftOperand: _as<SDartPattern>(node.leftOperand)!,
      operator: node.operator.lexeme,
      rightOperand: _as<SDartPattern>(node.rightOperand)!,
    );
  }

  SCastPattern _convertCastPattern(analyzer.CastPattern node) {
    return SCastPattern(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern)!,
      type: _as<SNamedType>(node.type)!,
    );
  }

  SRelationalPattern _convertRelationalPattern(
    analyzer.RelationalPattern node,
  ) {
    return SRelationalPattern(
      offset: node.offset,
      length: node.length,
      operator: node.operator.lexeme,
      operand: _as<SExpression>(node.operand)!,
    );
  }

  SNullCheckPattern _convertNullCheckPattern(analyzer.NullCheckPattern node) {
    return SNullCheckPattern(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern)!,
      operator: node.operator.lexeme,
    );
  }

  SNullAssertPattern _convertNullAssertPattern(
    analyzer.NullAssertPattern node,
  ) {
    return SNullAssertPattern(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern)!,
      operator: node.operator.lexeme,
    );
  }

  SParenthesizedPattern _convertParenthesizedPattern(
    analyzer.ParenthesizedPattern node,
  ) {
    return SParenthesizedPattern(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern)!,
    );
  }

  SRestPatternElement _convertRestPatternElement(
    analyzer.RestPatternElement node,
  ) {
    return SRestPatternElement(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern),
    );
  }

  // ============================================================================
  // Pattern statement / expression converters
  // ============================================================================

  SPatternAssignment _convertPatternAssignment(
    analyzer.PatternAssignment node,
  ) {
    return SPatternAssignment(
      offset: node.offset,
      length: node.length,
      pattern: _as<SDartPattern>(node.pattern)!,
      expression: _as<SExpression>(node.expression)!,
    );
  }

  SPatternVariableDeclaration _convertPatternVariableDeclaration(
    analyzer.PatternVariableDeclaration node,
  ) {
    return SPatternVariableDeclaration(
      offset: node.offset,
      length: node.length,
      keyword: node.keyword.lexeme,
      pattern: _as<SDartPattern>(node.pattern)!,
      expression: _as<SExpression>(node.expression)!,
    );
  }

  SPatternVariableDeclarationStatement
  _convertPatternVariableDeclarationStatement(
    analyzer.PatternVariableDeclarationStatement node,
  ) {
    return SPatternVariableDeclarationStatement(
      offset: node.offset,
      length: node.length,
      declaration: _as<SPatternVariableDeclaration>(node.declaration)!,
    );
  }

  // ============================================================================
  // Reference converters
  // ============================================================================

  SFunctionReference _convertFunctionReference(
    analyzer.FunctionReference node,
  ) {
    return SFunctionReference(
      offset: node.offset,
      length: node.length,
      function: _as<SExpression>(node.function)!,
      typeArguments: _as<STypeArgumentList>(node.typeArguments),
    );
  }

  SConstructorReference _convertConstructorReference(
    analyzer.ConstructorReference node,
  ) {
    return SConstructorReference(
      offset: node.offset,
      length: node.length,
      constructorName: _as<SConstructorName>(node.constructorName)!,
    );
  }

  // ============================================================================
  // Extension type converters
  // ============================================================================

  SExtensionTypeDeclaration _convertExtensionTypeDeclaration(
    analyzer.ExtensionTypeDeclaration node,
  ) {
    return SExtensionTypeDeclaration(
      offset: node.offset,
      length: node.length,
      metadata: _convertAnnotations(node.metadata),
      namePart: _convertClassNamePart(node.namePart),
      implementsClause: convert(node.implementsClause) as SImplementsClause?,
      body: _convertClassBody(node.body),
    );
  }

  // ============================================================================
  // Helper methods
  // ============================================================================

  // ============================================================================
  // Typed conversion helpers
  // ============================================================================

  /// Convert and cast to a specific node type. Returns null if source is null.
  ///
  /// An unhandled node reaches [_SUnknownNode], which satisfies no [T] the
  /// callers ask for, so this used to fail as `type '_SUnknownNode' is not a
  /// subtype of type 'SIdentifier?' in type cast` — a message naming neither
  /// the construct nor where it was. The reference interpreter answers the
  /// same source with "Unsupported AST node 'X' at offset N", and a consumer
  /// cannot act on the first but can on the second.
  T? _as<T extends SAstNode>(analyzer.AstNode? node) {
    final converted = convert(node);
    _rejectUnknown(converted, node);
    return converted as T?;
  }

  /// Convert a list of nodes and cast each to a specific type.
  ///
  /// The pattern this replaced — `if (convert(node) case final T result)` —
  /// DROPPED anything that did not match, so an unsupported statement in a
  /// block simply vanished and the script ran without it. A silent omission is
  /// the worst of the three failure modes because the result is a tree that
  /// interprets consistently and wrongly. Only [_SUnknownNode] is rejected:
  /// a genuine type mismatch is still filtered, which is what callers passing
  /// mixed lists rely on.
  List<T> _nodesAs<T extends SAstNode>(Iterable<analyzer.AstNode> nodes) {
    final result = <T>[];
    for (final node in nodes) {
      final converted = convert(node);
      _rejectUnknown(converted, node);
      if (converted == null) continue;
      // A node of another type is a converter defect, not something to drop:
      // filtering here once discarded every named argument in silence.
      if (converted is! T) {
        throw StateError(
          'AstConverter: ${node.runtimeType} at offset ${node.offset} became '
          '${converted.runtimeType}, which is not a $T',
        );
      }
      result.add(converted);
    }
    return result;
  }

  /// Throws when [converted] is the placeholder for a node type `convert` does
  /// not handle, naming the analyzer type and offset the way the reference
  /// interpreter does.
  void _rejectUnknown(SAstNode? converted, analyzer.AstNode? source) {
    if (converted is! _SUnknownNode) return;
    throw UnsupportedError(
      "Unsupported AST node '${converted.originalType}' at offset "
      '${converted.offset}. The analyzer-to-mirror copier has no conversion '
      'for this node type, so the construct cannot be interpreted. '
      '${source is analyzer.AstNode ? 'Source: `${source.toSource()}`. ' : ''}'
      'Add a dispatch arm in AstConverter.convert() for it.',
    );
  }

  /// Convert a list of nodes
  List<SAstNode> _convertNodes(List<analyzer.AstNode> nodes) {
    final result = <SAstNode>[];
    for (final node in nodes) {
      final converted = convert(node);
      if (converted != null) {
        result.add(converted);
      }
    }
    return result;
  }

  /// Convert annotations/metadata
  List<SAnnotation> _convertAnnotations(
    analyzer.NodeList<analyzer.Annotation> metadata,
  ) {
    final result = <SAnnotation>[];
    for (final annotation in metadata) {
      result.add(_convertAnnotation(annotation));
    }
    return result;
  }
}

/// Unknown node placeholder
class _SUnknownNode extends SAstNode {
  @override
  final int offset;
  @override
  final int length;
  final String originalType;

  _SUnknownNode({
    required this.offset,
    required this.length,
    required this.originalType,
  });

  @override
  String get nodeType => 'Unknown';

  @override
  Map<String, dynamic> toJson() => {
    'nodeType': nodeType,
    'offset': offset,
    'length': length,
    'originalType': originalType,
  };

  @override
  T? accept<T>(SAstVisitor<T> visitor) => null;

  @override
  void visitChildren(SAstVisitor visitor) {}
}
