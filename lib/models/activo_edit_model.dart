class ActivoPatch {
  final String? estado;
  final String? estadoUso;
  final String? userCustodio;
  final String? urlImg;

  const ActivoPatch({
    this.estado,
    this.estadoUso,
    this.userCustodio,
    this.urlImg,
  });
  ActivoPatch copyWith({
    String? estado,
    String? estadoUso,
    String? userCustodio,
    String? urlImg,
  }) {
    return ActivoPatch(
      estado: estado ?? this.estado,
      estadoUso: estadoUso ?? this.estadoUso,
      userCustodio: userCustodio ?? this.userCustodio,
      urlImg: urlImg ?? this.urlImg,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (estado != null) 'estado': estado,
      if (estadoUso != null) 'estadoUso': estadoUso,
      if (userCustodio != null) 'userCustodio': userCustodio,
      if (urlImg != null) 'urlImg': urlImg,
    };
  }

  bool get isEmpty =>
      estado == null &&
      estadoUso == null &&
      userCustodio == null &&
      urlImg == null;

  @override
  String toString() {
    return 'ActivoPatch(estado: $estado, estadoUso: $estadoUso, userCustodio: $userCustodio, urlImg: $urlImg)';
  }
}
