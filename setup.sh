#!/bin/bash
mkdir -p src
cat > package.json <<'FIM_DO_ARQUIVO'
{
  "name": "boneco-remotion",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "remotion studio",
    "build": "remotion render boneco out/boneco.mp4"
  },
  "dependencies": {
    "@remotion/cli": "^4.0.0",
    "react": "^18.3.1",
    "react-dom": "^18.3.1",
    "remotion": "^4.0.0"
  },
  "devDependencies": {
    "@types/react": "^18.3.1",
    "typescript": "^5.4.0"
  }
}
FIM_DO_ARQUIVO
cat > tsconfig.json <<'FIM_DO_ARQUIVO'
{
  "compilerOptions": {
    "target": "ES2018",
    "module": "commonjs",
    "jsx": "react-jsx",
    "strict": true,
    "noEmit": true,
    "lib": ["es2020", "dom"],
    "esModuleInterop": true,
    "skipLibCheck": true
  },
  "include": ["src"]
}
FIM_DO_ARQUIVO
cat > remotion.config.ts <<'FIM_DO_ARQUIVO'
import { Config } from "@remotion/cli/config";

Config.setVideoImageFormat("jpeg");
Config.setOverwriteOutput(true);
FIM_DO_ARQUIVO
cat > src/index.ts <<'FIM_DO_ARQUIVO'
import { registerRoot } from "remotion";
import { Root } from "./Root";

registerRoot(Root);
FIM_DO_ARQUIVO
cat > src/Root.tsx <<'FIM_DO_ARQUIVO'
import React from "react";
import { Composition } from "remotion";
import { BonecoComp } from "./BonecoComp";
import { Teste } from "./Teste";

export const Root: React.FC = () => {
  return (
    <>
      <Composition
        id="boneco"
        component={BonecoComp}
        durationInFrames={150}
        fps={30}
        width={1080}
        height={1920}
      />
      <Composition
        id="Teste"
        component={Teste}
        durationInFrames={300}
        fps={30}
        width={1080}
        height={1920}
      />
    </>
  );
};
FIM_DO_ARQUIVO
cat > src/boneco.tsx <<'FIM_DO_ARQUIVO'
import React from "react";

/**
 * Boneco stick cabeçudo.
 * Cada parte é um componente separado (<g>) com rotação em torno da sua
 * articulação, pra você animar depois. Ângulos em graus.
 * Coordenadas do desenho: viewBox 0 0 400 800.
 */

export const COR = "#000";
const TRACO = 6;

// Articulações (pontos de pivô)
export const PESCOCO = { x: 200, y: 240 };
export const OMBRO = { x: 200, y: 290 };
export const QUADRIL = { x: 200, y: 480 };

type ParteProps = {
  /** rotação em graus em torno da articulação */
  rotacao?: number;
  /** deslocamento extra opcional */
  x?: number;
  y?: number;
  children?: React.ReactNode;
};

const Parte: React.FC<ParteProps & { pivo: { x: number; y: number } }> = ({
  pivo,
  rotacao = 0,
  x = 0,
  y = 0,
  children,
}) => (
  <g transform={`translate(${x} ${y}) rotate(${rotacao} ${pivo.x} ${pivo.y})`}>
    {children}
  </g>
);

const linha = (x1: number, y1: number, x2: number, y2: number) => (
  <line
    x1={x1}
    y1={y1}
    x2={x2}
    y2={y2}
    stroke={COR}
    strokeWidth={TRACO}
    strokeLinecap="round"
  />
);

export const Cabeca: React.FC<ParteProps> = (props) => (
  <Parte pivo={PESCOCO} {...props}>
    <circle cx={200} cy={130} r={110} fill="#fff" stroke={COR} strokeWidth={4} />
    <circle cx={160} cy={130} r={9} fill={COR} />
    <circle cx={240} cy={130} r={9} fill={COR} />
  </Parte>
);

export const Tronco: React.FC<ParteProps> = (props) => (
  <Parte pivo={QUADRIL} {...props}>
    {linha(PESCOCO.x, PESCOCO.y, QUADRIL.x, QUADRIL.y)}
  </Parte>
);

export const BracoEsq: React.FC<ParteProps> = (props) => (
  <Parte pivo={OMBRO} {...props}>
    {linha(OMBRO.x, OMBRO.y, 110, 430)}
  </Parte>
);

export const BracoDir: React.FC<ParteProps> = (props) => (
  <Parte pivo={OMBRO} {...props}>
    {linha(OMBRO.x, OMBRO.y, 290, 430)}
  </Parte>
);

export const PernaEsq: React.FC<ParteProps> = (props) => (
  <Parte pivo={QUADRIL} {...props}>
    {linha(QUADRIL.x, QUADRIL.y, 145, 700)}
  </Parte>
);

export const PernaDir: React.FC<ParteProps> = (props) => (
  <Parte pivo={QUADRIL} {...props}>
    {linha(QUADRIL.x, QUADRIL.y, 255, 700)}
  </Parte>
);

export type BonecoProps = {
  /** altura em px do SVG (a largura segue a proporção 1:2) */
  height?: number;
  cabeca?: ParteProps;
  tronco?: ParteProps;
  bracoEsq?: ParteProps;
  bracoDir?: ParteProps;
  pernaEsq?: ParteProps;
  pernaDir?: ParteProps;
};

export const Boneco: React.FC<BonecoProps> = ({
  height = 1100,
  cabeca,
  tronco,
  bracoEsq,
  bracoDir,
  pernaEsq,
  pernaDir,
}) => (
  <svg
    viewBox="0 0 400 800"
    height={height}
    width={height / 2}
    style={{ overflow: "visible" }}
  >
    <PernaEsq {...pernaEsq} />
    <PernaDir {...pernaDir} />
    <Tronco {...tronco} />
    <BracoEsq {...bracoEsq} />
    <BracoDir {...bracoDir} />
    <Cabeca {...cabeca} />
  </svg>
);
FIM_DO_ARQUIVO
cat > src/BonecoComp.tsx <<'FIM_DO_ARQUIVO'
import React from "react";
import { AbsoluteFill } from "remotion";
import { Boneco } from "./boneco";

export const BonecoComp: React.FC = () => {
  return (
    <AbsoluteFill
      style={{
        backgroundColor: "#141418",
        justifyContent: "center",
        alignItems: "center",
      }}
    >
      <Boneco height={1100} />
    </AbsoluteFill>
  );
};
FIM_DO_ARQUIVO
cat > src/Teste.tsx <<'FIM_DO_ARQUIVO'
import React from "react";
import { AbsoluteFill, Easing, interpolate, useCurrentFrame } from "remotion";
import { Boneco } from "./boneco";

const LARGURA = 1080;
const ALTURA_BONECO = 1100; // largura do svg = 550
const CHAO_Y = 1300; // topo do chão
const PES_NO_SVG = (700 / 800) * ALTURA_BONECO; // pés do boneco dentro do svg
const FIM_CAMINHADA = 100; // frame em que ele para

export const Teste: React.FC = () => {
  const frame = useCurrentFrame();

  // Entrada pela esquerda até o meio da tela (desacelera até parar)
  const centroX = interpolate(frame, [0, FIM_CAMINHADA], [-300, LARGURA / 2], {
    extrapolateRight: "clamp",
    easing: Easing.out(Easing.quad),
  });

  // Intensidade da caminhada: 1 andando, 0 parado
  const andando = interpolate(frame, [0, 75, FIM_CAMINHADA], [1, 1, 0], {
    extrapolateRight: "clamp",
  });
  const passo = Math.sin(frame * 0.45) * 28 * andando;

  // Respiração leve depois que para (ciclo de ~3s)
  const respira = Math.sin((frame / 90) * Math.PI * 2);
  const escalaY = 1 + 0.012 * respira;
  const bracoRespira = 2 * respira;

  return (
    <AbsoluteFill style={{ backgroundColor: "#141418" }}>
      {/* chão */}
      <div
        style={{
          position: "absolute",
          left: 0,
          right: 0,
          top: CHAO_Y,
          bottom: 0,
          backgroundColor: "#1f1f27",
          borderTop: "6px solid #33333d",
        }}
      />

      {/* boneco */}
      <div
        style={{
          position: "absolute",
          left: centroX - ALTURA_BONECO / 4,
          top: CHAO_Y - PES_NO_SVG,
          transform: `scaleY(${escalaY})`,
          transformOrigin: `50% ${PES_NO_SVG}px`,
        }}
      >
        <Boneco
          height={ALTURA_BONECO}
          pernaEsq={{ rotacao: passo }}
          pernaDir={{ rotacao: -passo }}
          bracoEsq={{ rotacao: -passo * 0.8 + bracoRespira }}
          bracoDir={{ rotacao: passo * 0.8 - bracoRespira }}
        />
      </div>
    </AbsoluteFill>
  );
};
FIM_DO_ARQUIVO
npm install && npm run dev
