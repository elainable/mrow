# Mrow Parser Theory

mrow 의 파서는 총 3 단계의 레이어를 거칩니다

MrowContext
MrowAssembly
MrowVM

VM 은 정말 unsafe 하기에 사용자에게 제공하는걸 추천하진 않습니다

그럼 어떻게 동작할까요

우선 VM 은 2가지 레이어가 있습니다

Context Layer
Stack/StackTry Layer

Context 는 peek, expect 등 파서에 필요한 요소를 사용합니다
Stack 과 StackTry 는 파서 호출과 에러 바운딩을 할때에 사용됩니다

그럼 만약 custom frame 을 만들고 싶다면 어떻게 해야할까요

assembly 와 context 를 조합해서 사용하여야 합니다
`prelude/choice.luau` 와 `prelude/uint.luau` 가 대표적으로 assembly 와 context 를 조합한 frame 입니다

disassembler 는 `tests/feature.disassembler.luau` 를 참고하세요

## TODO

트레이스백 뷰어

