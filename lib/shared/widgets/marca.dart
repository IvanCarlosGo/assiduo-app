import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/marca.dart';
import '../models/escola.dart';

/// Símbolo da plataforma: uma pessoa de braços no ar a dizer "presente!",
/// desenhada com um visto. Mesma geometria de `public/img/marca/simbolo.svg`
/// (grelha de 100×100).
class SimboloMarca extends StatelessWidget {
  const SimboloMarca({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Marca.nome,
      image: true,
      child: CustomPaint(size: Size.square(size), painter: _SimboloPainter()),
    );
  }
}

class _SimboloPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(24 * k)),
      Paint()..color = Marca.azul,
    );
    canvas.drawCircle(Offset(45 * k, 33 * k), 9 * k, Paint()..color = Marca.sol);
    canvas.drawPath(
      Path()
        ..moveTo(27 * k, 51 * k)
        ..lineTo(43 * k, 67 * k)
        ..lineTo(72 * k, 42 * k),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11 * k
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SimboloPainter oldDelegate) => false;
}

/// Nome da plataforma, com a letra da marca (Plus Jakarta Sans ExtraBold).
class NomeMarca extends StatelessWidget {
  const NomeMarca({super.key, this.fontSize = 32, this.color = Marca.tinta});

  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      Marca.nome,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.02 * fontSize,
        color: color,
      ),
    );
  }
}

/// Assinatura discreta "com Assídua", usada depois do login.
class AssinaturaMarca extends StatelessWidget {
  const AssinaturaMarca({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SimboloMarca(size: 18),
        const SizedBox(width: 8),
        Text.rich(
          TextSpan(
            text: 'com ',
            children: [
              TextSpan(
                text: Marca.nome,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: Marca.tinta),
              ),
              const TextSpan(text: ' · ${Marca.slogan}'),
            ],
          ),
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// Logótipo da escola; sem logótipo (ou se não carregar), mostra o monograma
/// da sigla na cor da escola.
class LogoEscola extends StatelessWidget {
  const LogoEscola({super.key, required this.escola, this.size = 44});

  final Escola escola;
  final double size;

  @override
  Widget build(BuildContext context) {
    final monograma = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: escola.cor, shape: BoxShape.circle),
      child: Text(
        escola.monograma,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
    final url = escola.logoUrl;
    if (url == null) return monograma;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        url,
        fit: BoxFit.contain,
        semanticLabel: 'Logótipo ${escola.nomeCurto}',
        errorBuilder: (_, _, _) => monograma,
      ),
    );
  }
}

/// Cabeçalho com a identidade da escola: logótipo, sigla e nome completo.
class CabecalhoEscola extends StatelessWidget {
  const CabecalhoEscola({super.key, required this.escola, this.logoSize = 44});

  final Escola escola;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final temSigla = escola.nomeCurto != escola.nome;
    return Row(
      children: [
        LogoEscola(escola: escola, size: logoSize),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                escola.nomeCurto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                  color: escola.cor,
                ),
              ),
              if (temSigla)
                Text(
                  escola.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary, height: 1.3),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
